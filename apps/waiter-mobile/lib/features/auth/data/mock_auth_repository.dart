import '../domain/auth_repository.dart';
import '../domain/user_session.dart';
import 'mock_users.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  @override
  Future<UserSession> signIn({
    required String username,
    required String password,
  }) async {
    await Future<void>.delayed(delay);
    final user = mockUsers[username.trim()];
    if (user == null || user.password != password) {
      throw const InvalidCredentialsException();
    }
    return user.session;
  }

  @override
  Future<void> signOut() async {}
}
