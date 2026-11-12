import 'user_session.dart';

/// Actions that may depend on the user's role in the future.
enum AppAction { closeCheck }

/// Single access check. It allows everything in V1, since the permission matrix
/// has not been defined yet (see docs/BACKEND_INTEGRATION.md).
bool canPerform(UserSession session, AppAction action) => true;
