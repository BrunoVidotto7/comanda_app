/// Linha da comanda, com base em `ICheckItem` (MODELS.md, 9.1).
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

/// Comanda aberta, com base em `IPosCheck` (MODELS.md, 9.7). O número da mesa
/// é provisório: os Models não têm esse campo na comanda.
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

  /// Corresponde a `isOpenedByPosEmployee`.
  final bool openedByPos;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);
}

enum CheckOrigin { all, app, pos }

/// Filtra por início do número da mesa e origem, da comanda mais antiga
/// para a mais recente.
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
