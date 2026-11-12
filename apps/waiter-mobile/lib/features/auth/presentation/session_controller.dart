import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/user_session.dart';

/// Sessão atual, mantida em memória: fechar o app exige novo login.
final sessionProvider = NotifierProvider<SessionController, UserSession?>(
  SessionController.new,
);

/// Restaurante da sessão, para as consultas das telas internas. Sem sessão,
/// lança [StateError]: essas telas só existem com alguém conectado.
final restaurantIdProvider = Provider<String>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) throw StateError('Sessão encerrada');
  return session.restaurantId;
});

class SessionController extends Notifier<UserSession?> {
  @override
  UserSession? build() => null;

  Future<void> signIn({
    required String username,
    required String password,
  }) async {
    state = await ref
        .read(authRepositoryProvider)
        .signIn(username: username, password: password);
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }
}
