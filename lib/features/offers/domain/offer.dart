/// How an [Offer] reduces an order's price.
enum DiscountType {
  /// `value` percent of the subtotal, optionally capped by `maxDiscount`.
  percent,

  /// A flat `value` off the subtotal.
  fixed;

  /// Parses the `discount_type` column.
  static DiscountType parse(String value) => switch (value) {
        'percent' => percent,
        'fixed' => fixed,
        _ => throw ArgumentError.value(value, 'discount_type'),
      };
}

/// How often an offer's promo code has already been redeemed, counted from
/// orders.
typedef OfferUsage = ({int total, int byUser});

/// Why an [Offer]'s promo code cannot be applied to a given cart.
///
/// Sealed so every route that answers a refused code must handle each reason.
sealed class OfferRejection {
  const OfferRejection();
}

/// No offer has this promo code, or the offer has been switched off.
///
/// A disabled offer is reported exactly like an unknown code, so a client
/// cannot tell retired codes apart from guesses.
class OfferNotFound extends OfferRejection {
  /// Constructs an [OfferNotFound].
  const OfferNotFound();
}

/// The offer's validity window has not opened yet.
class OfferNotStarted extends OfferRejection {
  /// Constructs an [OfferNotStarted].
  const OfferNotStarted();
}

/// The offer's validity window has closed.
class OfferExpired extends OfferRejection {
  /// Constructs an [OfferExpired].
  const OfferExpired();
}

/// The offer is tied to a different restaurant.
class OfferWrongRestaurant extends OfferRejection {
  /// Constructs an [OfferWrongRestaurant].
  const OfferWrongRestaurant();
}

/// The cart is below the offer's minimum order amount.
class OfferMinOrderNotMet extends OfferRejection {
  /// Constructs an [OfferMinOrderNotMet] for the required [minOrderAmount].
  const OfferMinOrderNotMet(this.minOrderAmount);

  /// The smallest subtotal the offer applies to.
  final double minOrderAmount;
}

/// The promo code has been redeemed as many times as it allows in total.
class OfferUsageLimitReached extends OfferRejection {
  /// Constructs an [OfferUsageLimitReached].
  const OfferUsageLimitReached();
}

/// This user has already redeemed the promo code as many times as allowed.
class OfferAlreadyUsed extends OfferRejection {
  /// Constructs an [OfferAlreadyUsed].
  const OfferAlreadyUsed();
}

/// A discount shown to customers, redeemed at checkout by its [promoCode].
class Offer {
  /// Constructs an [Offer].
  const Offer({
    required this.id,
    required this.promoCode,
    required this.titleEn,
    required this.titleRu,
    required this.titleUz,
    required this.discountType,
    required this.discountValue,
    this.descriptionEn,
    this.descriptionRu,
    this.descriptionUz,
    this.image,
    this.minOrderAmount,
    this.maxDiscount,
    this.restaurantId,
    this.startsAt,
    this.expiresAt,
    this.usageLimit,
    this.perUserLimit,
    this.isActive = true,
  });

  /// Builds an [Offer] from a database column map.
  factory Offer.fromRow(Map<String, dynamic> row) {
    return Offer(
      id: row['id'] as int,
      promoCode: row['promo_code'] as String,
      titleEn: row['title_en'] as String,
      titleRu: row['title_ru'] as String,
      titleUz: row['title_uz'] as String,
      descriptionEn: row['description_en'] as String?,
      descriptionRu: row['description_ru'] as String?,
      descriptionUz: row['description_uz'] as String?,
      image: row['image'] as String?,
      discountType: DiscountType.parse(row['discount_type'] as String),
      discountValue: (row['discount_value'] as num).toDouble(),
      minOrderAmount: (row['min_order_amount'] as num?)?.toDouble(),
      maxDiscount: (row['max_discount'] as num?)?.toDouble(),
      restaurantId: row['restaurant_id'] as int?,
      startsAt: row['starts_at'] as DateTime?,
      expiresAt: row['expires_at'] as DateTime?,
      usageLimit: row['usage_limit'] as int?,
      perUserLimit: row['per_user_limit'] as int?,
      isActive: row['is_active'] as bool,
    );
  }

  /// Normalises a typed promo code to the stored form: trimmed and
  /// upper-cased, so `welcome10 ` and `WELCOME10` are the same code.
  static String normalizeCode(String input) => input.trim().toUpperCase();

  /// Offer identifier.
  final int id;

  /// The code customers type at checkout, stored upper-case.
  final String promoCode;

  /// English title.
  final String titleEn;

  /// Russian title.
  final String titleRu;

  /// Uzbek title.
  final String titleUz;

  /// English description.
  final String? descriptionEn;

  /// Russian description.
  final String? descriptionRu;

  /// Uzbek description.
  final String? descriptionUz;

  /// Banner image: an absolute URL or a host-relative `/assets/...` path.
  final String? image;

  /// Whether [discountValue] is a percentage or a flat amount.
  final DiscountType discountType;

  /// Percent (0–100] for [DiscountType.percent], or an amount for
  /// [DiscountType.fixed].
  final double discountValue;

  /// The smallest subtotal the offer applies to, if any.
  final double? minOrderAmount;

  /// The most a percentage offer can take off, if capped.
  final double? maxDiscount;

  /// The only restaurant the offer is valid at, or null for any.
  final int? restaurantId;

  /// When the offer becomes valid, or null for already.
  final DateTime? startsAt;

  /// When the offer stops being valid, or null for never.
  final DateTime? expiresAt;

  /// Total redemptions allowed across all users, or null for unlimited.
  final int? usageLimit;

  /// Redemptions allowed per user, or null for unlimited.
  final int? perUserLimit;

  /// Whether the offer is switched on.
  final bool isActive;

  /// Whether the offer is switched on and inside its validity window at [now].
  bool isLiveAt(DateTime now) =>
      isActive &&
      (startsAt == null || !now.isBefore(startsAt!)) &&
      (expiresAt == null || now.isBefore(expiresAt!));

  /// Checks whether the offer applies to a cart worth [subtotal] at
  /// [restaurantId] at time [now], given how often it was already [used].
  ///
  /// Returns the rejection, or null when the offer applies. Pure, so every
  /// rule is unit-testable; the repository re-checks the usage limits inside
  /// the order's transaction, since [used] can go stale between this check
  /// and the order being saved.
  OfferRejection? reject({
    required double subtotal,
    required int restaurantId,
    required DateTime now,
    required OfferUsage used,
  }) {
    if (!isActive) return const OfferNotFound();
    if (startsAt != null && now.isBefore(startsAt!)) {
      return const OfferNotStarted();
    }
    if (expiresAt != null && !now.isBefore(expiresAt!)) {
      return const OfferExpired();
    }
    if (this.restaurantId != null && this.restaurantId != restaurantId) {
      return const OfferWrongRestaurant();
    }
    if (minOrderAmount != null && subtotal < minOrderAmount!) {
      return OfferMinOrderNotMet(minOrderAmount!);
    }
    if (usageLimit != null && used.total >= usageLimit!) {
      return const OfferUsageLimitReached();
    }
    if (perUserLimit != null && used.byUser >= perUserLimit!) {
      return const OfferAlreadyUsed();
    }
    return null;
  }

  /// The amount this offer takes off a cart worth [subtotal].
  ///
  /// Never more than [subtotal], so an order cannot go negative, and rounded
  /// to two decimals so percentages do not leave floating-point residue.
  double discountFor(double subtotal) {
    final raw = switch (discountType) {
      DiscountType.percent => subtotal * discountValue / 100,
      DiscountType.fixed => discountValue,
    };
    final cap = maxDiscount;
    final capped = cap != null && raw > cap ? cap : raw;
    final clamped = capped > subtotal ? subtotal : capped;
    return (clamped * 100).roundToDouble() / 100;
  }

  /// The public JSON representation: what a customer may see.
  ///
  /// Usage limits are left out; they are an operator concern.
  Map<String, dynamic> toJson() => {
        'id': id,
        'promo_code': promoCode,
        'title_en': titleEn,
        'title_ru': titleRu,
        'title_uz': titleUz,
        'description_en': descriptionEn,
        'description_ru': descriptionRu,
        'description_uz': descriptionUz,
        'image': image,
        'discount_type': discountType.name,
        'discount_value': discountValue,
        'min_order_amount': minOrderAmount,
        'max_discount': maxDiscount,
        'restaurant_id': restaurantId,
        'starts_at': startsAt?.toIso8601String(),
        'expires_at': expiresAt?.toIso8601String(),
      };
}
