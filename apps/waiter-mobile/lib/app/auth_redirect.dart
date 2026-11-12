import 'routes.dart';

/// Devolve o destino obrigatório conforme a sessão, ou `null` para permanecer.
String? authRedirect({required bool isSignedIn, required String location}) {
  final isOnLogin = location == AppRoutes.login;
  if (!isSignedIn) return isOnLogin ? null : AppRoutes.login;
  return isOnLogin ? AppRoutes.table : null;
}
