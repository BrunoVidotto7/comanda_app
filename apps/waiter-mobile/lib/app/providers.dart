import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/data/mock_auth_repository.dart';
import '../features/auth/data/mock_users.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/tables/data/mock_table_repository.dart';
import '../features/tables/domain/table_repository.dart';

// Ponto único de troca entre os mocks e as implementações reais.

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(),
);

final tableRepositoryProvider = Provider<TableRepository>(
  (ref) => MockTableRepository(),
);

/// Dica exibida no login. Deve ser `null` com a autenticação real.
final loginHintProvider = Provider<String?>((ref) => mockLoginHint);
