import '../../order/domain/order_draft.dart';
import '../domain/table_check.dart';
import 'mock_checks.dart';

/// Memory shared by the order and check mocks, so that a submitted order
/// appears on the table's check. Resets with the app.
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

  /// Adds the lines to the table's check, opening it if needed.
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

  /// Returns `false` when the table has no open check.
  bool close(String restaurantId, String tableNumber) =>
      _checks[restaurantId]?.remove(tableNumber) != null;
}
