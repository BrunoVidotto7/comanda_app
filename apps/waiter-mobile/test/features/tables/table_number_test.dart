import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/tables/domain/table_number.dart';

void main() {
  group('appendTableDigit', () {
    test('acrescenta o dígito ao fim do número', () {
      expect(appendTableDigit('1', '2'), '12');
    });

    test('limita o número a quatro dígitos', () {
      expect(appendTableDigit('1234', '5'), '1234');
    });

    test('ignora zero à esquerda, para 07 e 7 serem a mesma mesa', () {
      expect(appendTableDigit('', '0'), '');
    });

    test('aceita zero depois do primeiro dígito', () {
      expect(appendTableDigit('1', '0'), '10');
    });
  });

  group('removeLastTableDigit', () {
    test('remove o último dígito', () {
      expect(removeLastTableDigit('12'), '1');
    });

    test('mantém o número vazio', () {
      expect(removeLastTableDigit(''), '');
    });
  });
}
