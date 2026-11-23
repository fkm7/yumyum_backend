import 'dart:async';

import 'package:dart_frog/dart_frog.dart';
import 'package:yumyum_backend/features/auth/presentation/authenticated_user.dart';
import 'package:yumyum_backend/features/offers/application/offer_service.dart';
import 'package:yumyum_backend/features/offers/presentation/offer_rejection_response.dart';

/// `POST /api/v1/user/offers/check`: previews a promo code against a cart.
///
/// Body: `{"promoCode": "WELCOME10", "restaurantId": 1, "subtotal": 45000}`.
/// Nothing is redeemed; the code is applied for real, and re-checked, when it
/// is passed as `promoCode` to `POST /api/v1/user/orders`.
FutureOr<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: 405);
  }

  final Object? body;
  try {
    body = await context.request.json();
  } catch (_) {
    return Response.json(statusCode: 400, body: {'error': 'Invalid JSON'});
  }
  if (body is! Map<String, dynamic>) {
    return Response.json(statusCode: 400, body: {'error': 'Invalid JSON'});
  }

  final promoCode = body['promoCode'];
  if (promoCode is! String || promoCode.trim().isEmpty) {
    return Response.json(
      statusCode: 422,
      body: {'error': 'promoCode is required'},
    );
  }

  final restaurantId = body['restaurantId'];
  if (restaurantId is! int) {
    return Response.json(
      statusCode: 422,
      body: {'error': 'restaurantId is required and must be an integer'},
    );
  }

  final subtotal = body['subtotal'];
  if (subtotal is! num || subtotal < 0) {
    return Response.json(
      statusCode: 422,
      body: {'error': 'subtotal is required and must be a non-negative number'},
    );
  }

  final quote = await context.read<OfferService>().quote(
        userId: context.read<AuthenticatedUser>().uid,
        promoCode: promoCode,
        restaurantId: restaurantId,
        subtotal: subtotal.toDouble(),
      );

  return switch (quote) {
    final OfferApplied applied => Response.json(body: applied.toJson()),
    OfferRejected(:final reason) => offerRejectionResponse(reason),
  };
}
