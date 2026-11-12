import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';

void main() {
  final repository = MockTableRepository(delay: Duration.zero);

  test('recognizes a table of the restaurant', () async {
    expect(
      await repository.tableExists(restaurantId: 'chill-burger', number: '12'),
      isTrue,
    );
  });

  test("does not recognize a number outside the restaurant's tables", () async {
    expect(
      await repository.tableExists(restaurantId: 'chill-burger', number: '999'),
      isFalse,
    );
  });

  test('keeps the tables isolated per restaurant', () async {
    expect(
      await repository.tableExists(restaurantId: 'bar-da-praca', number: '12'),
      isFalse,
    );
  });

  test('does not recognize tables of an unknown restaurant', () async {
    expect(
      await repository.tableExists(restaurantId: 'outro', number: '1'),
      isFalse,
    );
  });
}
