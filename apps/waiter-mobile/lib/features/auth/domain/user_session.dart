/// Sessão do usuário. Tipo provisório: os Models não definem usuário,
/// autenticação nem perfis (ver docs/BACKEND_INTEGRATION.md).
class UserSession {
  const UserSession({
    required this.userId,
    required this.displayName,
    required this.restaurantId,
    required this.restaurantName,
  });

  final String userId;
  final String displayName;

  /// Texto opaco: o formato definitivo depende do backend.
  final String restaurantId;
  final String restaurantName;
}
