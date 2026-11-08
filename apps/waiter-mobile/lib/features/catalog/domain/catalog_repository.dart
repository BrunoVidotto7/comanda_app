import 'catalog.dart';

abstract interface class CatalogRepository {
  Future<Catalog> getCatalog({required String restaurantId});
}
