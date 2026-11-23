import 'dart:async';

import 'package:dart_frog/dart_frog.dart';
import 'package:yumyum_backend/features/catalog/application/catalog_service.dart';

FutureOr<Response> onRequest(RequestContext context, int id) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final menuCategories =
      await context.read<CatalogService>().getMenuCategories(id);

  return Response.json(
    body: {
      'menu_categories': menuCategories.map((e) => e.toJson()).toList(),
    },
  );
}
