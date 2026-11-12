import 'routes.dart';

/// Returns the required destination for the session, or `null` to stay.
String? authRedirect({required bool isSignedIn, required String location}) {
  final isOnLogin = location == AppRoutes.login;
  if (!isSignedIn) return isOnLogin ? null : AppRoutes.login;
  return isOnLogin ? AppRoutes.table : null;
}
