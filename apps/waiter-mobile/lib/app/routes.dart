import 'package:go_router/go_router.dart';

/// App paths. Screens navigate through these helpers, never through loose text.
abstract final class AppRoutes {
  static const login = '/login';
  static const table = '/mesa';
  static const openTables = '/mesas-abertas';
  static const menu = '/cardapio';

  /// Table number parameter in the table flow paths.
  static const tableParam = 'numero';

  static String tableDetail(String number) => '$table/$number';
  static String tableItems(String number) => '$table/$number/itens';
  static String tableItem(String number) => '$table/$number/itens/produto';
  static String tableReview(String number) => '$table/$number/itens/resumo';
  static String tableSent(String number) => '$table/$number/enviado';
  static String tableClose(String number) => '$table/$number/fechar';
}

extension TableRouteState on GoRouterState {
  /// Table number of the routes under `/mesa/:numero`.
  String get tableNumber => pathParameters[AppRoutes.tableParam]!;
}
