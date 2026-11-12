import 'package:go_router/go_router.dart';

/// Caminhos do app. As telas navegam por estes helpers, nunca por texto solto.
abstract final class AppRoutes {
  static const login = '/login';
  static const table = '/mesa';
  static const openTables = '/mesas-abertas';
  static const menu = '/cardapio';

  /// Parâmetro do número da mesa nos caminhos do fluxo da mesa.
  static const tableParam = 'numero';

  static String tableDetail(String number) => '$table/$number';
  static String tableItems(String number) => '$table/$number/itens';
  static String tableItem(String number) => '$table/$number/itens/produto';
  static String tableReview(String number) => '$table/$number/itens/resumo';
  static String tableSent(String number) => '$table/$number/enviado';
  static String tableClose(String number) => '$table/$number/fechar';
}

extension TableRouteState on GoRouterState {
  /// Número da mesa das rotas abaixo de `/mesa/:numero`.
  String get tableNumber => pathParameters[AppRoutes.tableParam]!;
}
