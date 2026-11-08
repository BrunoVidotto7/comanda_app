import 'table_check.dart';

class CheckNotFoundException implements Exception {
  const CheckNotFoundException();
}

/// Consulta e fechamento de comandas. O fechamento não recebe pagamento:
/// as regras e formas de pagamento ainda não foram definidas.
abstract interface class CheckRepository {
  Future<List<TableCheck>> getOpenChecks({required String restaurantId});

  /// Devolve `null` quando a mesa não tem comanda aberta.
  Future<TableCheck?> getCheck({
    required String restaurantId,
    required String tableNumber,
  });

  /// Lança [CheckNotFoundException] quando a mesa não tem comanda aberta.
  Future<void> closeCheck({
    required String restaurantId,
    required String tableNumber,
  });
}
