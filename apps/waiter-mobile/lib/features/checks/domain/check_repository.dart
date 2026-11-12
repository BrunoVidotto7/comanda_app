import 'table_check.dart';

class CheckNotFoundException implements Exception {
  const CheckNotFoundException();
}

/// Viewing and closing checks. Closing takes no payment: the payment rules and
/// methods have not been defined yet.
abstract interface class CheckRepository {
  Future<List<TableCheck>> getOpenChecks({required String restaurantId});

  /// Returns `null` when the table has no open check.
  Future<TableCheck?> getCheck({
    required String restaurantId,
    required String tableNumber,
  });

  /// Throws [CheckNotFoundException] when the table has no open check.
  Future<void> closeCheck({
    required String restaurantId,
    required String tableNumber,
  });
}
