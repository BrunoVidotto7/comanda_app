import '../domain/table_repository.dart';
import 'mock_tables.dart';

class MockTableRepository implements TableRepository {
  MockTableRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  @override
  Future<bool> tableExists({
    required String restaurantId,
    required String number,
  }) async {
    await Future<void>.delayed(delay);
    return mockTablesByRestaurant[restaurantId]?.contains(number) ?? false;
  }
}
