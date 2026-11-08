import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';

void main() {
  final repository = MockTableRepository(delay: Duration.zero);

  test('reconhece uma mesa do restaurante', () async {
    expect(
      await repository.tableExists(restaurantId: 'chill-burger', number: '12'),
      isTrue,
    );
  });

  test('não reconhece um número fora das mesas do restaurante', () async {
    expect(
      await repository.tableExists(restaurantId: 'chill-burger', number: '999'),
      isFalse,
    );
  });

  test('mantém as mesas isoladas por restaurante', () async {
    expect(
      await repository.tableExists(restaurantId: 'bar-da-praca', number: '12'),
      isFalse,
    );
  });

  test('não reconhece mesas de um restaurante desconhecido', () async {
    expect(
      await repository.tableExists(restaurantId: 'outro', number: '1'),
      isFalse,
    );
  });
}
