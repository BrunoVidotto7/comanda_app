import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/tables/domain/table_number.dart';

void main() {
  group('appendTableDigit', () {
    test('appends the digit to the end of the number', () {
      expect(appendTableDigit('1', '2'), '12');
    });

    test('limits the number to four digits', () {
      expect(appendTableDigit('1234', '5'), '1234');
    });

    test('ignores a leading zero, so 07 and 7 are the same table', () {
      expect(appendTableDigit('', '0'), '');
    });

    test('accepts zero after the first digit', () {
      expect(appendTableDigit('1', '0'), '10');
    });
  });

  group('removeLastTableDigit', () {
    test('removes the last digit', () {
      expect(removeLastTableDigit('12'), '1');
    });

    test('keeps an empty number', () {
      expect(removeLastTableDigit(''), '');
    });
  });
}
