import '../../order/domain/order_draft.dart';
import '../domain/table_check.dart';
import 'mock_checks.dart';

/// Memória compartilhada pelos mocks de pedido e de comanda, para que um
/// pedido enviado apareça na comanda da mesa. Reinicia junto com o app.
class MockCheckStore {
  MockCheckStore({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    seedMockChecks(_clock()).forEach((restaurantId, checks) {
      _checks[restaurantId] = {
        for (final check in checks) check.tableNumber: check,
      };
    });
  }

  final DateTime Function() _clock;
  final Map<String, Map<String, TableCheck>> _checks = {};

  List<TableCheck> openChecks(String restaurantId) =>
      _checks[restaurantId]?.values.toList() ?? const [];

  TableCheck? check(String restaurantId, String tableNumber) =>
      _checks[restaurantId]?[tableNumber];

  /// Acrescenta as linhas à comanda da mesa, abrindo-a se preciso.
  void addOrder(
    String restaurantId,
    String tableNumber,
    String orderNumber,
    List<OrderLine> orderLines,
  ) {
    final existing = check(restaurantId, tableNumber);
    final lines = [
      ...?existing?.lines,
      for (final line in orderLines) _toCheckLine(line),
    ];
    (_checks[restaurantId] ??= {})[tableNumber] = TableCheck(
      number: existing?.number ?? orderNumber,
      tableNumber: tableNumber,
      lines: lines,
      totalCents: lines.fold(0, (sum, line) => sum + line.totalCents),
      openedAt: existing?.openedAt ?? _clock(),
      openedByPos: existing?.openedByPos ?? false,
    );
  }

  static CheckLine _toCheckLine(OrderLine line) {
    final configuration = line.configuration;
    return CheckLine(
      name: configuration.product.name,
      quantity: configuration.quantity,
      details: configuration.summary,
      notes: configuration.notes,
      totalCents: configuration.totalCents,
    );
  }

  /// Devolve `false` quando a mesa não tem comanda aberta.
  bool close(String restaurantId, String tableNumber) =>
      _checks[restaurantId]?.remove(tableNumber) != null;
}
