import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) =>
    File(path).readAsStringSync().replaceAll('\r\n', '\n');

void main() {
  for (final restaurant in ['chill-burger', 'bar-da-praca']) {
    test('o cardápio mock de $restaurant está sincronizado', () {
      expect(
        _read('assets/mock/restaurants/$restaurant/menu.json'),
        _read('../../contracts/fixtures/restaurants/$restaurant/menu.json'),
        reason: 'Rode node scripts/sync-fixtures.mjs na raiz do repositório.',
      );
    });
  }
}
