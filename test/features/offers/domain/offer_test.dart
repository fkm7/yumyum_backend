import 'package:test/test.dart';
import 'package:yumyum_backend/features/offers/domain/offer.dart';

/// An offer with only the rule under test set.
Offer _offer({
  DiscountType discountType = DiscountType.fixed,
  double discountValue = 1,
  double? minOrderAmount,
  double? maxDiscount,
  int? restaurantId,
  DateTime? startsAt,
  DateTime? expiresAt,
  int? usageLimit,
  int? perUserLimit,
  bool isActive = true,
}) =>
    Offer(
      id: 1,
      promoCode: 'CODE',
      titleEn: 'Offer',
      titleRu: 'Предложение',
      titleUz: 'Taklif',
      discountType: discountType,
      discountValue: discountValue,
      minOrderAmount: minOrderAmount,
      maxDiscount: maxDiscount,
      restaurantId: restaurantId,
      startsAt: startsAt,
      expiresAt: expiresAt,
      usageLimit: usageLimit,
      perUserLimit: perUserLimit,
      isActive: isActive,
    );

void main() {
  final now = DateTime.utc(2026, 11, 23, 12);
  const unused = (total: 0, byUser: 0);

  OfferRejection? reject(
    Offer offer, {
    double subtotal = 50000,
    int restaurantId = 1,
    OfferUsage used = unused,
  }) =>
      offer.reject(
        subtotal: subtotal,
        restaurantId: restaurantId,
        now: now,
        used: used,
      );

  group('normalizeCode', () {
    test('trims and upper-cases', () {
      expect(Offer.normalizeCode('  welcome10 '), equals('WELCOME10'));
    });
  });

  group('reject', () {
    test('accepts a plain offer', () {
      expect(reject(_offer()), isNull);
    });

    test('hides a disabled offer as not found', () {
      expect(reject(_offer(isActive: false)), isA<OfferNotFound>());
    });

    test('refuses before the window opens and from the moment it closes', () {
      final early = _offer(startsAt: now.add(const Duration(seconds: 1)));
      final late = _offer(expiresAt: now);

      expect(reject(early), isA<OfferNotStarted>());
      expect(reject(late), isA<OfferExpired>());
    });

    test('accepts inside the window', () {
      final open = _offer(
        startsAt: now,
        expiresAt: now.add(const Duration(days: 1)),
      );
      expect(reject(open), isNull);
    });

    test('is limited to its restaurant', () {
      final scoped = _offer(restaurantId: 1);

      expect(reject(scoped), isNull);
      expect(reject(scoped, restaurantId: 2), isA<OfferWrongRestaurant>());
    });

    test('reports the minimum the cart missed', () {
      final minimum = _offer(minOrderAmount: 30000);

      expect(reject(minimum, subtotal: 30000), isNull);
      expect(
        reject(minimum, subtotal: 29999),
        isA<OfferMinOrderNotMet>()
            .having((r) => r.minOrderAmount, 'minOrderAmount', 30000),
      );
    });

    test('enforces the total and per-user limits', () {
      final limited = _offer(usageLimit: 5, perUserLimit: 2);

      expect(reject(limited, used: (total: 4, byUser: 1)), isNull);
      expect(
        reject(limited, used: (total: 5, byUser: 0)),
        isA<OfferUsageLimitReached>(),
      );
      expect(
        reject(limited, used: (total: 2, byUser: 2)),
        isA<OfferAlreadyUsed>(),
      );
    });
  });

  group('isLiveAt', () {
    test('needs the offer on and inside its window', () {
      expect(_offer().isLiveAt(now), isTrue);
      expect(_offer(isActive: false).isLiveAt(now), isFalse);
      expect(_offer(expiresAt: now).isLiveAt(now), isFalse);
      expect(
        _offer(startsAt: now.add(const Duration(hours: 1))).isLiveAt(now),
        isFalse,
      );
    });
  });

  group('discountFor', () {
    test('takes a percentage', () {
      final percent = _offer(
        discountType: DiscountType.percent,
        discountValue: 10,
      );
      expect(percent.discountFor(45000), equals(4500));
    });

    test('caps a percentage at maxDiscount', () {
      final capped = _offer(
        discountType: DiscountType.percent,
        discountValue: 50,
        maxDiscount: 20000,
      );
      expect(capped.discountFor(100000), equals(20000));
    });

    test('never takes more than the subtotal', () {
      final flat = _offer(discountValue: 5000);
      expect(flat.discountFor(3000), equals(3000));
      expect(flat.discountFor(8000), equals(5000));
    });

    test('rounds to two decimals', () {
      final odd = _offer(
        discountType: DiscountType.percent,
        discountValue: 15,
      );
      expect(odd.discountFor(33.33), equals(5));
    });
  });
}
