import 'package:yumyum_backend/features/catalog/domain/product.dart';

/// A line item captured on an order.
///
/// This is persisted as JSONB, so the key names below are a storage format as
/// well as a wire format: changing one changes how existing rows read back.
class OrderProduct {
  /// Constructs an [OrderProduct].
  const OrderProduct({
    required this.id,
    required this.price,
    required this.count,
    required this.subTotal,
    required this.status,
    required this.image,
    required this.titleEn,
    required this.titleRu,
    required this.titleUz,
    required this.category,
    required this.description,
    required this.institution,
  });

  /// Captures a [Product] at the requested [count], pricing the line.
  factory OrderProduct.from(Product product, int count) {
    return OrderProduct(
      id: product.id,
      price: product.price,
      count: count,
      subTotal: product.price * count,
      status: product.status,
      image: product.image,
      titleEn: product.titleEn,
      titleRu: product.titleRu,
      titleUz: product.titleUz,
      // Only the id is captured, matching the persisted JSONB shape; see the
      // class doc.
      category: product.category.id,
      description: product.description,
      institution: product.restaurantId,
    );
  }

  /// Rebuilds an [OrderProduct] from persisted JSONB.
  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    return OrderProduct(
      id: json['id'] as int,
      price: (json['price'] as num).toDouble(),
      count: json['count'] as int,
      subTotal: (json['sub_total'] as num).toDouble(),
      status: json['status'] as String?,
      image: json['image'] as String?,
      titleEn: json['title_en'] as String?,
      titleRu: json['title_ru'] as String?,
      titleUz: json['title_uz'] as String?,
      category: json['category'] as int?,
      description: json['description'] as String?,
      institution: json['institution'] as int?,
    );
  }

  /// Identifier of the ordered product.
  final int id;

  /// Unit price at the time the order was placed.
  final double price;

  /// How many units were ordered.
  final int count;

  /// Line total: [price] multiplied by [count].
  final double subTotal;

  /// Availability status at the time the order was placed.
  final String? status;

  /// URL of the product image.
  final String? image;

  /// English title.
  final String? titleEn;

  /// Russian title.
  final String? titleRu;

  /// Uzbek title.
  final String? titleUz;

  /// Identifier of the product's category.
  final int? category;

  /// Free-text description.
  final String? description;

  /// Identifier of the restaurant the product belongs to.
  final int? institution;

  /// The JSON representation of this line item.
  ///
  /// `total` duplicates [subTotal]. It previously carried the running cart
  /// total accumulated so far, which made it meaningless per line; it is kept
  /// only so existing clients keep parsing, and new clients should read
  /// `sub_total`.
  Map<String, dynamic> toJson() => {
        'id': id,
        'price': price,
        'total': subTotal,
        'count': count,
        'status': status,
        'image': image,
        'title_en': titleEn,
        'title_ru': titleRu,
        'title_uz': titleUz,
        'category': category,
        'sub_total': subTotal,
        'description': description,
        'institution': institution,
      };
}

/// A model class representing a placed order.
class Order {
  /// Constructs an [Order].
  const Order({
    required this.id,
    required this.userId,
    required this.cost,
    required this.status,
    required this.orderTime,
    required this.restaurantInfo,
    required this.products,
    required this.deliveryAddress,
    required this.courier,
    required this.paymentDetail,
    this.addressId,
    this.paymentMethodId,
    this.discount = 0,
    this.promoCode,
    double? subtotal,
  }) : subtotal = subtotal ?? cost + discount;

  /// Builds an [Order] from a database column map.
  factory Order.fromMap(Map<String, dynamic> map) {
    return Order(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      cost: (map['cost'] as num).toDouble(),
      status: map['status'] as String,
      orderTime: map['order_time'] as DateTime,
      restaurantInfo: map['restaurant_info'] as Map<String, dynamic>,
      products: (map['products'] as List<dynamic>)
          .map((e) => OrderProduct.fromJson(e as Map<String, dynamic>))
          .toList(),
      addressId: map['address_id'] as String?,
      deliveryAddress: map['delivery_address'] as Map<String, dynamic>?,
      courier: map['courier'] as Map<String, dynamic>?,
      paymentMethodId: map['payment_method_id'] as String?,
      paymentDetail: map['payment_detail'] as Map<String, dynamic>?,
      subtotal: (map['subtotal'] as num?)?.toDouble(),
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      promoCode: map['promo_code'] as String?,
    );
  }

  /// Order identifier.
  final String id;

  /// Identifier of the user who placed the order.
  final String? userId;

  /// What the customer pays: [subtotal] minus [discount].
  final double cost;

  /// Sum of the line items, before any discount.
  final double subtotal;

  /// Amount taken off by [promoCode]; 0 when none was used.
  final double discount;

  /// The promo code of the offer this order redeemed, if any.
  final String? promoCode;

  /// Fulfilment status.
  final String status;

  /// When the order was placed.
  final DateTime orderTime;

  /// Snapshot of the restaurant at the time of ordering.
  final Map<String, dynamic> restaurantInfo;

  /// The ordered line items.
  final List<OrderProduct> products;

  /// Identifier of the saved `Address` used for delivery, if any.
  ///
  /// This is a live reference and can go stale (the address may later be
  /// edited or deleted); [deliveryAddress] is the point-in-time snapshot
  /// that stays accurate regardless.
  final String? addressId;

  /// Structured delivery address snapshot, if supplied.
  final Map<String, dynamic>? deliveryAddress;

  /// Assigned courier, if any.
  final Map<String, dynamic>? courier;

  /// Identifier of the saved `PaymentMethod` used, if any.
  ///
  /// Same staleness caveat as [addressId]: [paymentDetail] is the snapshot.
  final String? paymentMethodId;

  /// Payment details snapshot, if any.
  final Map<String, dynamic>? paymentDetail;

  /// This order with [discount] taken off by the offer redeemed with
  /// [code].
  Order withOffer(String code, double discount) => Order(
        id: id,
        userId: userId,
        subtotal: subtotal,
        discount: discount,
        promoCode: code,
        cost: subtotal - discount,
        status: status,
        orderTime: orderTime,
        restaurantInfo: restaurantInfo,
        products: products,
        addressId: addressId,
        deliveryAddress: deliveryAddress,
        courier: courier,
        paymentMethodId: paymentMethodId,
        paymentDetail: paymentDetail,
      );

  /// The JSON representation of this order.
  ///
  /// [orderTime] is serialised to ISO-8601 here rather than at each call site.
  Map<String, dynamic> toJson() => {
        'id': id,
        'cost': cost,
        'subtotal': subtotal,
        'discount': discount,
        'promo_code': promoCode,
        'status': status,
        'order_time': orderTime.toIso8601String(),
        'restaurant_info': restaurantInfo,
        'products': products.map((p) => p.toJson()).toList(),
        'address_id': addressId,
        'delivery_address': deliveryAddress,
        'courier': courier,
        'payment_method_id': paymentMethodId,
        'payment_detail': paymentDetail,
      };
}
