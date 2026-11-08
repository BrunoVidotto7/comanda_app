import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/mock_auth_repository.dart';
import '../features/auth/data/mock_users.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/catalog/data/mock_catalog_repository.dart';
import '../features/catalog/domain/catalog_repository.dart';
import '../features/checks/data/mock_check_repository.dart';
import '../features/checks/data/mock_check_store.dart';
import '../features/checks/domain/check_repository.dart';
import '../features/order/data/mock_order_repository.dart';
import '../features/order/domain/order_repository.dart';
import '../features/tables/data/mock_table_repository.dart';
import '../features/tables/domain/table_repository.dart';

// Ponto único de troca entre os mocks e as implementações reais.

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

final tableRepositoryProvider = Provider<TableRepository>(
  (ref) => MockTableRepository(),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => MockCatalogRepository(),
);

final _mockCheckStoreProvider = Provider((ref) => MockCheckStore());

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => MockOrderRepository(store: ref.watch(_mockCheckStoreProvider)),
);

final checkRepositoryProvider = Provider<CheckRepository>(
  (ref) => MockCheckRepository(store: ref.watch(_mockCheckStoreProvider)),
);

/// Dica exibida no login. Deve ser `null` com a autenticação real.
final loginHintProvider = Provider<String?>((ref) => mockLoginHint);
