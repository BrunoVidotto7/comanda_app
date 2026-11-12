import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/core/money.dart';

void main() {
  test('formats cents as reais', () {
    expect(formatBrl(950), 'R\$ 9,50');
  });

  test('keeps two digits for cents', () {
    expect(formatBrl(1205), 'R\$ 12,05');
  });

  test('separates thousands with a dot', () {
    expect(formatBrl(123456789), 'R\$ 1.234.567,89');
  });

  test('converts the contract value without rounding error', () {
    expect(toCents(8.95), 895);
    expect(toCents(1.1), 110);
  });
}
