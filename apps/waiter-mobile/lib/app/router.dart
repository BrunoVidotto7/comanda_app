import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/catalog/presentation/catalog_screen.dart';
import '../features/catalog/presentation/menu_consult_screen.dart';
import '../features/checks/presentation/close_check_screen.dart';
import '../features/checks/presentation/open_tables_screen.dart';
import '../features/order/presentation/item_screen.dart';
import '../features/order/presentation/order_sent_screen.dart';
import '../features/order/presentation/review_screen.dart';
import '../features/order/presentation/submit_order_controller.dart';
import '../features/tables/presentation/table_entry_screen.dart';
import '../features/tables/presentation/table_screen.dart';
import 'auth_redirect.dart';
import 'main_shell.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => sessionChanges.value++);

  /// Screens of the table flow: they open full screen over the tabs. The ones
  /// that depend on `extra` use [redirect] to go back to the previous screen of
  /// the flow when it is missing, as in a direct link.
  GoRoute tableRoute(
    String path,
    Widget Function(GoRouterState state) build, {
    GoRouterRedirect? redirect,
    List<RouteBase> routes = const [],
  }) => GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    redirect: redirect,
    builder: (context, state) => build(state),
    routes: routes,
  );

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.table,
    refreshListenable: sessionChanges,
    redirect: (context, state) => authRedirect(
      isSignedIn: ref.read(sessionProvider) != null,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.table,
                builder: (context, state) => const TableEntryScreen(),
                routes: [
                  tableRoute(
                    ':${AppRoutes.tableParam}',
                    (state) => TableScreen(number: state.tableNumber),
                    routes: [
                      tableRoute(
                        'itens',
                        (state) =>
                            CatalogScreen(tableNumber: state.tableNumber),
                        routes: [
                          tableRoute(
                            'produto',
                            (state) => ItemScreen(
                              tableNumber: state.tableNumber,
                              request: state.extra! as ItemEditorRequest,
                            ),
                            redirect: (context, state) =>
                                state.extra is ItemEditorRequest
                                ? null
                                : AppRoutes.tableItems(state.tableNumber),
                          ),
                          tableRoute(
                            'resumo',
                            (state) =>
                                ReviewScreen(tableNumber: state.tableNumber),
                          ),
                        ],
                      ),
                      tableRoute(
                        'fechar',
                        (state) =>
                            CloseCheckScreen(tableNumber: state.tableNumber),
                      ),
                      tableRoute(
                        'enviado',
                        (state) => OrderSentScreen(
                          tableNumber: state.tableNumber,
                          summary: state.extra! as OrderSentSummary,
                        ),
                        redirect: (context, state) =>
                            state.extra is OrderSentSummary
                            ? null
                            : AppRoutes.tableDetail(state.tableNumber),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.openTables,
                builder: (context, state) => const OpenTablesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.menu,
                builder: (context, state) => const MenuConsultScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});
