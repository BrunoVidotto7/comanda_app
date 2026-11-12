import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/user_session.dart';

/// Current session, kept in memory: closing the app requires a new login.
final sessionProvider = NotifierProvider<SessionController, UserSession?>(
  SessionController.new,
);

/// The session's restaurant, for the queries of the inner screens. Without a
/// session, throws [StateError]: those screens only exist with someone signed
/// in.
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
