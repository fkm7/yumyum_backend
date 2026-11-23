import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';
import 'package:yumyum_backend/features/addresses/application/address_service.dart';
import 'package:yumyum_backend/features/addresses/domain/address_repository.dart';
import 'package:yumyum_backend/features/offers/application/offer_service.dart';
import 'package:yumyum_backend/features/offers/domain/offer.dart';
import 'package:yumyum_backend/features/offers/domain/offer_repository.dart';
import 'package:yumyum_backend/features/orders/application/order_service.dart';
import 'package:yumyum_backend/features/orders/domain/build_order.dart';
import 'package:yumyum_backend/features/orders/domain/cart_item.dart';
import 'package:yumyum_backend/features/orders/domain/order.dart';
import 'package:yumyum_backend/features/orders/domain/order_repository.dart';
import 'package:yumyum_backend/features/payments/application/payment_method_service.dart';
import 'package:yumyum_backend/features/payments/domain/payment_repository.dart';

import '../../../helpers/entities.dart';
import '../../../helpers/test_context.dart';

class _MockAddressRepository extends Mock implements AddressRepository {}

class _MockPaymentRepository extends Mock implements PaymentRepository {}

/// Stores created orders in memory, so tests can see what was saved.
class _InMemoryOrders implements OrderRepository {
  final Map<String, Order> saved = {};

  /// Makes the next promo redemption lose a race, as if another order had
  /// just taken the code's last use.
  bool loseNextRedemption = false;

  @override
  Future<Order> create(Order order) async => saved[order.id] = order;

  @override
  Future<Order?> createRedeemingOffer(Order order) async {
    if (loseNextRedemption) {
      loseNextRedemption = false;
      return null;
    }
    return saved[order.id] = order;
  }

  @override
  Future<Order?> findById(String id) async => saved[id];

  @override
  Future<List<Order>> findByUser(String userId) async =>
      saved.values.where((o) => o.userId == userId).toList();
}

/// Serves fixed offers and counts redemptions from the saved orders.
class _InMemoryOffers implements OfferRepository {
  _InMemoryOffers(this.orders);

  final _InMemoryOrders orders;
  final Map<String, Offer> byCode = {};

  @override
  Future<List<Offer>> findLive(DateTime now) async =>
      byCode.values.where((o) => o.isLiveAt(now)).toList();

  @override
  Future<Offer?> findByPromoCode(String promoCode) async => byCode[promoCode];

  @override
  Future<OfferUsage> usage(String code, String userId) async {
    final used = orders.saved.values.where((o) => o.promoCode == code);
    return (
      total: used.length,
      byUser: used.where((o) => o.userId == userId).length,
    );
  }
}

void main() {
  late _MockAddressRepository addresses;
  late _MockPaymentRepository payments;
  late MockRestaurantRepository restaurants;
  late MockProductRepository products;
  late _InMemoryOrders orders;
  late _InMemoryOffers offers;
  late OrderService service;

  const items = [CartItem(productId: 1, count: 2)];

  setUp(() {
    addresses = _MockAddressRepository();
    payments = _MockPaymentRepository();
    restaurants = MockRestaurantRepository();
    products = MockProductRepository();
    orders = _InMemoryOrders();
    offers = _InMemoryOffers(orders);
    offers.byCode['TEN'] = const Offer(
      id: 1,
      promoCode: 'TEN',
      titleEn: '10% off',
      titleRu: 'Скидка 10%',
      titleUz: '10% chegirma',
      discountType: DiscountType.percent,
      discountValue: 10,
      perUserLimit: 1,
    );

    when(() => addresses.findById('address-1'))
        .thenAnswer((_) async => testAddress());
    when(() => addresses.findById('foreign-address'))
        .thenAnswer((_) async => testAddress(userId: 'someone-else'));
    when(() => payments.findById('card-1'))
        .thenAnswer((_) async => testPaymentMethod());
    when(() => payments.findById('foreign-card'))
        .thenAnswer((_) async => testPaymentMethod(userId: 'someone-else'));
    when(() => restaurants.findById(1))
        .thenAnswer((_) async => testRestaurant());
    when(() => restaurants.findById(2))
        .thenAnswer((_) async => testRestaurant(id: 2, isOpen: false));
    when(() => restaurants.findById(999)).thenAnswer((_) async => null);
    when(() => products.findByIds(any()))
        .thenAnswer((_) async => [testProduct()]);

    service = OrderService(
      orders: orders,
      restaurants: restaurants,
      products: products,
      addresses: AddressService(addresses),
      paymentMethods: PaymentMethodService(payments),
      offers: OfferService(
        offers,
        now: () => DateTime.utc(2026, 11, 4, 12),
      ),
      now: () => DateTime.utc(2026, 11, 4, 12),
    );
  });

  Future<PlaceOrderResult> place({
    int restaurantId = 1,
    String addressId = 'address-1',
    String? paymentMethodId,
    String? promoCode,
  }) =>
      service.place(
        userId: 'user-1',
        restaurantId: restaurantId,
        items: items,
        addressId: addressId,
        paymentMethodId: paymentMethodId,
        promoCode: promoCode,
      );

  group('place', () {
    test('prices and saves the order for the caller', () async {
      final result = await place(paymentMethodId: 'card-1');

      final order = (result as OrderPlaced).order;
      expect(order.userId, equals('user-1'));
      expect(order.cost, equals(20000));
      expect(order.orderTime, equals(DateTime.utc(2026, 11, 4, 12)));
      expect(orders.saved, contains(order.id));
    });

    test('allows an order with no payment method', () async {
      expect(await place(), isA<OrderPlaced>());
    });

    // A foreign id must look exactly like a missing one.
    test("treats another user's address as not found", () async {
      final result = await place(addressId: 'foreign-address');

      expect(result, isA<OrderAddressNotFound>());
      expect(orders.saved, isEmpty);
    });

    test("treats another user's payment method as not found", () async {
      final result = await place(paymentMethodId: 'foreign-card');

      expect(result, isA<OrderPaymentMethodNotFound>());
      expect(orders.saved, isEmpty);
    });

    test('reports an unknown restaurant', () async {
      expect(await place(restaurantId: 999), isA<OrderRestaurantNotFound>());
    });

    test('passes pricing failures through without saving', () async {
      final result = await place(restaurantId: 2);

      expect(
        result,
        isA<OrderRejected>()
            .having((r) => r.reason, 'reason', isA<RestaurantClosed>()),
      );
      expect(orders.saved, isEmpty);
    });
  });

  group('place with an offer promo code', () {
    test('takes the discount off and records the code', () async {
      final result = await place(promoCode: ' ten ');

      final order = (result as OrderPlaced).order;
      expect(order.subtotal, equals(20000));
      expect(order.discount, equals(2000));
      expect(order.cost, equals(18000));
      expect(order.promoCode, equals('TEN'));
      expect(orders.saved[order.id]!.promoCode, equals('TEN'));
    });

    test('refuses an unknown code without saving', () async {
      final result = await place(promoCode: 'NOPE');

      expect(
        result,
        isA<OrderOfferRejected>()
            .having((r) => r.reason, 'reason', isA<OfferNotFound>()),
      );
      expect(orders.saved, isEmpty);
    });

    test('refuses a code the user has already used up', () async {
      await place(promoCode: 'TEN');
      final result = await place(promoCode: 'TEN');

      expect(
        result,
        isA<OrderOfferRejected>()
            .having((r) => r.reason, 'reason', isA<OfferAlreadyUsed>()),
      );
      expect(orders.saved, hasLength(1));
    });

    test('reports a lost redemption race as a usage limit', () async {
      orders.loseNextRedemption = true;

      final result = await place(promoCode: 'TEN');

      expect(
        result,
        isA<OrderOfferRejected>()
            .having((r) => r.reason, 'reason', isA<OfferUsageLimitReached>()),
      );
      expect(orders.saved, isEmpty);
    });

    test('checks the cart before the code', () async {
      final result = await place(restaurantId: 2, promoCode: 'NOPE');

      expect(result, isA<OrderRejected>());
    });

    test('places an order without a code at full price', () async {
      final order = (await place() as OrderPlaced).order;

      expect(order.discount, equals(0));
      expect(order.subtotal, equals(order.cost));
      expect(order.promoCode, isNull);
    });
  });

  group('find', () {
    test("hides another user's order", () async {
      final placed = (await place() as OrderPlaced).order;

      expect(await service.find('user-1', placed.id), isNotNull);
      expect(await service.find('someone-else', placed.id), isNull);
    });
  });
}
