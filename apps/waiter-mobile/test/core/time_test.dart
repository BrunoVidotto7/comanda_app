import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/core/time.dart';

void main() {
  test('formata hora e minuto com dois dígitos', () {
    expect(formatTime(DateTime(2026, 11, 9, 8, 5)), '08:05');
  });
}
