/// Check line, based on `ICheckItem` (MODELS.md, 9.1).
class CheckLine {
  const CheckLine({
    required this.name,
    required this.quantity,
    required this.details,
    required this.notes,
    required this.totalCents,
  });

  final String name;
  final int quantity;
  final List<String> details;
  final String notes;
  final int totalCents;
}

/// Open check, based on `IPosCheck` (MODELS.md, 9.7). The table number is
/// provisional: the Models do not have this field on the check.
class TableCheck {
  const TableCheck({
    required this.number,
    required this.tableNumber,
    required this.lines,
    required this.totalCents,
    required this.openedAt,
    required this.openedByPos,
  });

  final String number;
  final String tableNumber;
  final List<CheckLine> lines;
  final int totalCents;
  final DateTime openedAt;

  /// Maps to `isOpenedByPosEmployee`.
  final bool openedByPos;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
}

enum CheckOrigin { all, app, pos }

/// Filters by the start of the table number and by origin, from the oldest
/// check to the newest.
List<TableCheck> filterChecks(
  List<TableCheck> checks, {
  String query = '',
  CheckOrigin origin = CheckOrigin.all,
}) {
  final term = query.trim();
  return checks
      .where((check) => check.tableNumber.startsWith(term))
      .where(
        (check) => switch (origin) {
          CheckOrigin.all => true,
          CheckOrigin.app => !check.openedByPos,
          CheckOrigin.pos => check.openedByPos,
        },
      )
      .toList()
    ..sort((a, b) => a.openedAt.compareTo(b.openedAt));
}
