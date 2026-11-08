import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/core/money.dart';

void main() {
  test('formata centavos em reais', () {
    expect(formatBrl(950), 'R\$ 9,50');
  });

  test('mantém dois dígitos de centavos', () {
    expect(formatBrl(1205), 'R\$ 12,05');
  });

  test('separa milhares com ponto', () {
    expect(formatBrl(123456789), 'R\$ 1.234.567,89');
  });

  test('converte o valor do contrato sem erro de arredondamento', () {
    expect(toCents(8.95), 895);
    expect(toCents(1.1), 110);
  });
}
