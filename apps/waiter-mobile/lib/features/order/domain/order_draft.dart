import 'item_configuration.dart';

class OrderLine {
  const OrderLine({required this.id, required this.configuration});

  final int id;
  final ItemConfiguration configuration;
}

/// Pedido em montagem para uma mesa, ainda não enviado.
class OrderDraft {
  const OrderDraft({this.lines = const []}) : _nextLineId = 1;

  const OrderDraft._(this.lines, this._nextLineId);

  final List<OrderLine> lines;
  final int _nextLineId;

  bool get isEmpty => lines.isEmpty;

  int get itemCount =>
      lines.fold(0, (sum, line) => sum + line.configuration.quantity);

  int get totalCents =>
      lines.fold(0, (sum, line) => sum + line.configuration.totalCents);

  OrderDraft add(ItemConfiguration configuration) => OrderDraft._([
    ...lines,
    OrderLine(id: _nextLineId, configuration: configuration),
  ], _nextLineId + 1);

  OrderDraft replace(int lineId, ItemConfiguration configuration) =>
      OrderDraft._([
        for (final line in lines)
          line.id == lineId
              ? OrderLine(id: lineId, configuration: configuration)
              : line,
      ], _nextLineId);

  OrderDraft setQuantity(int lineId, int quantity) {
    final line = lines.firstWhere((l) => l.id == lineId);
    return replace(lineId, line.configuration.withQuantity(quantity));
  }

  OrderDraft remove(int lineId) =>
      OrderDraft._(lines.where((l) => l.id != lineId).toList(), _nextLineId);

  OrderDraft restore(OrderLine line, int index) => OrderDraft._(
    [...lines]..insert(index.clamp(0, lines.length), line),
    _nextLineId,
  );
}
