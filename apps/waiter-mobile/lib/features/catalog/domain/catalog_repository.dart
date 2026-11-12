import 'catalog.dart';

/// Loaded menu, without the section hours applied yet. Resolving it for another
/// time does not require a new query.
abstract interface class CatalogMenu {
  Catalog resolveAt(DateTime now);
}

abstract interface class CatalogRepository {
  Future<CatalogMenu> getMenu({required String restaurantId});
}
