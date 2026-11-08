/// Consulta de mesas. Os Models só definem a validação pelo número
/// (`ValidateTableRequest`); a entidade mesa ainda não existe no contrato.
abstract interface class TableRepository {
  Future<bool> tableExists({
    required String restaurantId,
    required String number,
  });
}
