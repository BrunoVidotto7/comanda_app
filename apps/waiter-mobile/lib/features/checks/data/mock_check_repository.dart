import '../domain/check_repository.dart';
import '../domain/table_check.dart';
import 'mock_check_store.dart';

class MockCheckRepository implements CheckRepository {
  MockCheckRepository({
    required this._store,
    this.delay = const Duration(milliseconds: 300),
  });

  final MockCheckStore _store;
  final Duration delay;

  @override
  Future<List<TableCheck>> getOpenChecks({required String restaurantId}) async {
    await Future<void>.delayed(delay);
    return _store.openChecks(restaurantId);
  }

  @override
  Future<TableCheck?> getCheck({
    required String restaurantId,
    required String tableNumber,
  }) async {
    await Future<void>.delayed(delay);
    return _store.check(restaurantId, tableNumber);
  }

  @override
  Future<void> closeCheck({
    required String restaurantId,
    required String tableNumber,
  }) async {
    await Future<void>.delayed(delay);
    if (!_store.close(restaurantId, tableNumber)) {
      throw const CheckNotFoundException();
    }
  }
}
