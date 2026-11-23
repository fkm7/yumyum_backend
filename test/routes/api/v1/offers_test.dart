import 'package:dart_frog/dart_frog.dart';
import 'package:test/test.dart';
import 'package:yumyum_backend/features/offers/application/offer_service.dart';
import 'package:yumyum_backend/features/offers/domain/offer.dart';
import 'package:yumyum_backend/features/offers/domain/offer_repository.dart';

import '../../../../routes/api/v1/offers/index.dart' as list_route;
import '../../../../routes/api/v1/user/offers/check.dart' as check_route;
import '../../../helpers/test_context.dart';

final _now = DateTime.utc(2026, 11, 23, 12);

final _offers = [
  const Offer(
    id: 1,
    promoCode: 'WELCOME10',
    titleEn: '10% off',
    titleRu: 'Скидка 10%',
    titleUz: '10% chegirma',
    discountType: DiscountType.percent,
    discountValue: 10,
  ),
  const Offer(
    id: 2,
    promoCode: 'SAVE5000',
    titleEn: '5 000 off',
    titleRu: 'Скидка 5 000',
    titleUz: '5 000 chegirma',
    discountType: DiscountType.fixed,
    discountValue: 5000,
    minOrderAmount: 30000,
  ),
  Offer(
    id: 3,
    promoCode: 'EXPIRED',
    titleEn: 'Gone',
    titleRu: 'Нет',
    titleUz: "Yo'q",
    discountType: DiscountType.fixed,
    discountValue: 1000,
    expiresAt: DateTime.utc(2025),
  ),
];

class _Offers implements OfferRepository {
  @override
  Future<List<Offer>> findLive(DateTime now) async =>
      _offers.where((o) => o.isLiveAt(now)).toList();

  @override
  Future<Offer?> findByPromoCode(String promoCode) async =>
      _offers.where((o) => o.promoCode == promoCode).firstOrNull;

  @override
  Future<OfferUsage> usage(String promoCode, String userId) async =>
      (total: 0, byUser: 0);
}

TestContext _context(Request request) => TestContext(request: request)
  ..authenticateAs('user-1')
  ..provide<OfferService>(OfferService(_Offers(), now: () => _now));

Future<Response> _list(Request request) =>
    Future.value(_context(request).context).then(list_route.onRequest);

Future<Response> _checkRoute(Request request) =>
    Future.value(_context(request).context).then(check_route.onRequest);

Future<Response> _check(Map<String, dynamic> body) =>
    _checkRoute(jsonRequest('POST', body: body));

void main() {
  group('GET /api/v1/offers', () {
    test('rejects every method except GET', () async {
      await expectMethodNotAllowed(_list, allowed: {'GET'});
    });

    test('lists only live offers, with their promo codes', () async {
      final response = await _list(jsonRequest('GET'));

      expect(response.statusCode, equals(200));
      final body = await jsonBody(response) as List<dynamic>;
      expect(
        body.map((o) => (o as Map<String, dynamic>)['promo_code']),
        equals(['WELCOME10', 'SAVE5000']),
      );
      expect(
        (body.first as Map<String, dynamic>).keys,
        isNot(contains('usage_limit')),
      );
    });
  });

  group('POST /api/v1/user/offers/check', () {
    test('rejects every method except POST', () async {
      await expectMethodNotAllowed(_checkRoute, allowed: {'POST'});
    });

    test('quotes the discount for a valid code, any case', () async {
      final response = await _check(
        {'promoCode': ' welcome10', 'restaurantId': 1, 'subtotal': 45000},
      );

      expect(response.statusCode, equals(200));
      final body = await jsonBody(response) as Map<String, dynamic>;
      expect(body['subtotal'], equals(45000));
      expect(body['discount'], equals(4500));
      expect(body['total'], equals(40500));
      expect(
        (body['offer'] as Map<String, dynamic>)['promo_code'],
        equals('WELCOME10'),
      );
    });

    test('answers 404 for an unknown code', () async {
      final response = await _check(
        {'promoCode': 'NOPE', 'restaurantId': 1, 'subtotal': 45000},
      );

      expect(response.statusCode, equals(404));
      expect(
        await jsonBody(response),
        equals({'error': 'Promo code not found', 'reason': 'not_found'}),
      );
    });

    test('answers 422 for an expired code', () async {
      final response = await _check(
        {'promoCode': 'EXPIRED', 'restaurantId': 1, 'subtotal': 45000},
      );

      expect(response.statusCode, equals(422));
      expect(
        (await jsonBody(response) as Map<String, dynamic>)['reason'],
        equals('expired'),
      );
    });

    test('names the minimum a cart missed', () async {
      final response = await _check(
        {'promoCode': 'SAVE5000', 'restaurantId': 1, 'subtotal': 10000},
      );

      expect(response.statusCode, equals(422));
      final body = await jsonBody(response) as Map<String, dynamic>;
      expect(body['reason'], equals('min_order_not_met'));
      expect(body['min_order_amount'], equals(30000));
    });

    test('validates the body', () async {
      for (final body in [
        {'restaurantId': 1, 'subtotal': 1},
        {'promoCode': ' ', 'restaurantId': 1, 'subtotal': 1},
        {'promoCode': 'X', 'subtotal': 1},
        {'promoCode': 'X', 'restaurantId': 1},
        {'promoCode': 'X', 'restaurantId': 1, 'subtotal': -1},
      ]) {
        final response = await _check(body);
        expect(response.statusCode, equals(422), reason: '$body');
      }
    });

    test('answers 400 for a non-object body', () async {
      final response = await _checkRoute(jsonRequest('POST', body: [1]));
      expect(response.statusCode, equals(400));
    });
  });
}
