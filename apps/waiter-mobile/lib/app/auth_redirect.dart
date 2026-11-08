abstract final class AppRoutes {
  static const login = '/login';
  static const table = '/mesa';
  static const openTables = '/mesas-abertas';
  static const menu = '/cardapio';

  static String tableDetail(String number) => '$table/$number';
  static String tableItems(String number) => '$table/$number/itens';
  static String tableItem(String number) => '$table/$number/itens/produto';
  static String tableReview(String number) => '$table/$number/itens/resumo';
  static String tableSent(String number) => '$table/$number/enviado';
  static String tableClose(String number) => '$table/$number/fechar';
}

/// Devolve o destino obrigatório conforme a sessão, ou `null` para permanecer.
String? authRedirect({required bool isSignedIn, required String location}) {
  final isOnLogin = location == AppRoutes.login;
  if (!isSignedIn) return isOnLogin ? null : AppRoutes.login;
  return isOnLogin ? AppRoutes.table : null;
}
