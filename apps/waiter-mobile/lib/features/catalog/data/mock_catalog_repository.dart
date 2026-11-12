import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/catalog_repository.dart';
import 'pos_menu_dto.dart';
import 'resolve_catalog.dart';

class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  @override
  Future<CatalogMenu> getMenu({required String restaurantId}) async {
    await Future<void>.delayed(delay);
    final json = await rootBundle.loadString(
      'assets/mock/restaurants/$restaurantId/menu.json',
      cache: false,
    );
    return PosCatalogMenu(
      PosMenuDto.fromJson(jsonDecode(json) as Map<String, dynamic>),
    );
  }
}
