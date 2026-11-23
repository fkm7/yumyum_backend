import 'package:dart_frog/dart_frog.dart';
import 'package:yumyum_backend/features/offers/domain/offer.dart';

/// The HTTP answer for a refused promo code.
///
/// Shared by the check and order routes so a client sees the same status,
/// message and machine-readable `reason` wherever a code is refused.
Response offerRejectionResponse(OfferRejection reason) {
  final (status, code, message, extra) = switch (reason) {
    OfferNotFound() => (404, 'not_found', 'Promo code not found', null),
    OfferNotStarted() =>
      (422, 'not_started', 'Promo code is not active yet', null),
    OfferExpired() => (422, 'expired', 'Promo code has expired', null),
    OfferWrongRestaurant() => (
        422,
        'wrong_restaurant',
        'Promo code is not valid at this restaurant',
        null,
      ),
    OfferMinOrderNotMet(:final minOrderAmount) => (
        422,
        'min_order_not_met',
        'Order is below the promo code minimum',
        {'min_order_amount': minOrderAmount},
      ),
    OfferUsageLimitReached() => (
        409,
        'usage_limit_reached',
        'Promo code has been fully redeemed',
        null,
      ),
    OfferAlreadyUsed() => (
        409,
        'already_used',
        'You have already used this promo code',
        null,
      ),
  };
  return Response.json(
    statusCode: status,
    body: {'error': message, 'reason': code, ...?extra},
  );
}
