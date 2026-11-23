import 'package:yumyum_backend/features/offers/domain/offer.dart';

/// Read access to the `offers` table and its redemption counts.
///
/// Offers are created by operators directly in the database; there is no
/// write API.
abstract class OfferRepository {
  /// Returns the offers that are switched on and inside their validity
  /// window at [now], soonest-expiring first.
  Future<List<Offer>> findLive(DateTime now);

  /// Returns the offer whose promo code is [promoCode] (already normalised),
  /// or null.
  Future<Offer?> findByPromoCode(String promoCode);

  /// How many orders have redeemed [promoCode] in total and by [userId].
  Future<OfferUsage> usage(String promoCode, String userId);
}
