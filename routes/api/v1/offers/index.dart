import 'dart:async';

import 'package:dart_frog/dart_frog.dart';
import 'package:yumyum_backend/features/offers/application/offer_service.dart';

/// `GET /api/v1/offers`: the offers a customer can use right now, each with
/// the promo code that redeems it.
FutureOr<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final offers = await context.read<OfferService>().live();
  return Response.json(body: offers.map((o) => o.toJson()).toList());
}
