import 'catalog.dart';

/// Cardápio carregado, ainda sem os horários das seções aplicados. Resolver
/// para outro horário não exige uma nova consulta.
abstract interface class CatalogMenu {
  Catalog resolveAt(DateTime now);
}

abstract interface class CatalogRepository {
  Future<CatalogMenu> getMenu({required String restaurantId});
}
