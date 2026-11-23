import 'package:yumyum_backend/features/offers/domain/offer.dart';
import 'package:yumyum_backend/features/offers/domain/offer_repository.dart';

/// The outcome of applying an offer's promo code to a cart.
sealed class OfferQuote {
  const OfferQuote();
}

/// The offer applies: [discount] comes off [subtotal].
class OfferApplied extends OfferQuote {
  /// Constructs an [OfferApplied].
  const OfferApplied({
    required this.offer,
    required this.subtotal,
    required this.discount,
  });

  /// The offer that applied.
  final Offer offer;

  /// The cart's price before the discount.
  final double subtotal;

  /// The amount taken off.
  final double discount;

  /// What the customer pays: [subtotal] minus [discount].
  double get total => subtotal - discount;

  /// The JSON representation of this quote.
  Map<String, dynamic> toJson() => {
        'offer': offer.toJson(),
        'subtotal': subtotal,
        'discount': discount,
        'total': total,
      };
}

/// The offer does not apply; [reason] says why.
class OfferRejected extends OfferQuote {
  /// Constructs an [OfferRejected].
  const OfferRejected(this.reason);

  /// Why the promo code was refused.
  final OfferRejection reason;
}

/// Lists offers and checks their promo codes against a user's cart.
class OfferService {
  /// Constructs an [OfferService].
  OfferService(
    OfferRepository offers, {
    DateTime Function() now = DateTime.now,
  })  : _offers = offers,
        _now = now;

  final OfferRepository _offers;
  final DateTime Function() _now;

  /// The offers a customer can use right now.
  Future<List<Offer>> live() => _offers.findLive(_now().toUtc());

  /// Applies [promoCode] to a [subtotal] cart from [restaurantId] for
  /// [userId].
  ///
  /// [promoCode] is user input; it is normalised here, so case and
  /// surrounding whitespace do not matter.
  Future<OfferQuote> quote({
    required String userId,
    required String promoCode,
    required int restaurantId,
    required double subtotal,
  }) async {
    final offer =
        await _offers.findByPromoCode(Offer.normalizeCode(promoCode));
    if (offer == null) return const OfferRejected(OfferNotFound());

    final reason = offer.reject(
      subtotal: subtotal,
      restaurantId: restaurantId,
      now: _now().toUtc(),
      used: await _offers.usage(offer.promoCode, userId),
    );
    if (reason != null) return OfferRejected(reason);

    return OfferApplied(
      offer: offer,
      subtotal: subtotal,
      discount: offer.discountFor(subtotal),
    );
  }
}
