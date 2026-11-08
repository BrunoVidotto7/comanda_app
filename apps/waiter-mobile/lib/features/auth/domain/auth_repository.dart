import 'user_session.dart';

class InvalidCredentialsException implements Exception {
  const InvalidCredentialsException();
}

abstract interface class AuthRepository {
  /// Lança [InvalidCredentialsException] quando usuário ou senha não conferem.
  Future<UserSession> signIn({
    required String username,
    required String password,
  });

  Future<void> signOut();
}
