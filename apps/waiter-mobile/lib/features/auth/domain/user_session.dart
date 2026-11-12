/// Roles mentioned in the specification. Provisional, like the session.
enum UserRole { waiter, cashier }

/// User session. Provisional type: the Models do not define user,
/// authentication or roles (see docs/BACKEND_INTEGRATION.md).
class UserSession {
  const UserSession({
    required this.userId,
    required this.displayName,
    required this.restaurantId,
    required this.restaurantName,
    required this.role,
  });

  final String userId;
  final String displayName;
  final UserRole role;

  /// Opaque text: the final format depends on the backend.
  final String restaurantId;
  final String restaurantName;
}
