/// Table queries. The Models only define validation by number
/// (`ValidateTableRequest`); the table entity does not exist in the contract
/// yet.
abstract interface class TableRepository {
  Future<bool> tableExists({
    required String restaurantId,
    required String number,
  });
}
