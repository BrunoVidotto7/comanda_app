import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/checks/domain/table_check.dart';

TableCheck _check(String table, {bool pos = false, int minute = 0}) =>
    TableCheck(
      number: 'C$table',
      tableNumber: table,
      lines: const [],
      totalCents: 0,
      openedAt: DateTime(2026, 11, 9, 18, minute),
      openedByPos: pos,
    );

final _checks = [
  _check('12', minute: 30),
  _check('3', pos: true, minute: 10),
  _check('15', pos: true, minute: 20),
];

List<String> _tables(List<TableCheck> checks) =>
    checks.map((c) => c.tableNumber).toList();

void main() {
  test('ordena da comanda mais antiga para a mais recente', () {
    expect(_tables(filterChecks(_checks)), ['3', '15', '12']);
  });

  test('busca pelo início do número da mesa', () {
    expect(_tables(filterChecks(_checks, query: '1')), ['15', '12']);
    expect(_tables(filterChecks(_checks, query: '5')), isEmpty);
  });

  test('ignora espaços em volta da busca', () {
    expect(_tables(filterChecks(_checks, query: ' 3 ')), ['3']);
  });

  test('filtra por origem da comanda', () {
    expect(_tables(filterChecks(_checks, origin: CheckOrigin.app)), ['12']);
    expect(_tables(filterChecks(_checks, origin: CheckOrigin.pos)), [
      '3',
      '15',
    ]);
  });

  test('conta as unidades das linhas', () {
    final check = TableCheck(
      number: '1',
      tableNumber: '1',
      lines: const [
        CheckLine(
          name: 'A',
          quantity: 2,
          details: [],
          notes: '',
          totalCents: 1,
        ),
        CheckLine(
          name: 'B',
          quantity: 1,
          details: [],
          notes: '',
          totalCents: 1,
        ),
      ],
      totalCents: 2,
      openedAt: DateTime(2026),
      openedByPos: false,
    );

    expect(check.itemCount, 3);
  });
}
