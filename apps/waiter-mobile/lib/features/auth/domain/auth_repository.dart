import 'user_session.dart';

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();
}

abstract interface class AuthRepository {
  /// Throws [InvalidCredentialsException] when the username or password does
  /// not match.
  Future<UserSession> signIn({
    required String username,
    required String password,
  });

  Future<void> signOut();
}
