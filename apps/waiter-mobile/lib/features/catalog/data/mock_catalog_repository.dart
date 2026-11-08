import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';
import 'pos_menu_dto.dart';
import 'resolve_catalog.dart';

class MockCatalogRepository implements CatalogRepository {
  MockCatalogRepository({
    this.delay = const Duration(milliseconds: 300),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration delay;
  final DateTime Function() _clock;

  /// Usa o relógio do aparelho, que está no restaurante, para os horários.
  @override
  Future<Catalog> getCatalog({required String restaurantId}) async {
    await Future<void>.delayed(delay);
    final json = await rootBundle.loadString(
      'assets/mock/restaurants/$restaurantId/menu.json',
      cache: false,
    );
    return resolveCatalog(
      PosMenuDto.fromJson(jsonDecode(json) as Map<String, dynamic>),
      now: _clock(),
    );
  }
}
