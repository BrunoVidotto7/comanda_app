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

final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => sessionChanges.value++);

  // As telas de produto e de confirmação dependem de `extra`. Sem ele, como
  // num link direto, a navegação volta à tela anterior do fluxo.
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
                  GoRoute(
                    path: ':numero',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) =>
                        TableScreen(number: state.pathParameters['numero']!),
                    routes: [
                      GoRoute(
                        path: 'itens',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => CatalogScreen(
                          tableNumber: state.pathParameters['numero']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'produto',
                            parentNavigatorKey: rootNavigatorKey,
                            redirect: (context, state) =>
                                state.extra is ItemEditorRequest
                                ? null
                                : AppRoutes.tableItems(
                                    state.pathParameters['numero']!,
                                  ),
                            builder: (context, state) => ItemScreen(
                              tableNumber: state.pathParameters['numero']!,
                              request: state.extra! as ItemEditorRequest,
                            ),
                          ),
                          GoRoute(
                            path: 'resumo',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => ReviewScreen(
                              tableNumber: state.pathParameters['numero']!,
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'fechar',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => CloseCheckScreen(
                          tableNumber: state.pathParameters['numero']!,
                        ),
                      ),
                      GoRoute(
                        path: 'enviado',
                        parentNavigatorKey: rootNavigatorKey,
                        redirect: (context, state) =>
                            state.extra is OrderSentSummary
                            ? null
                            : AppRoutes.tableDetail(
                                state.pathParameters['numero']!,
                              ),
                        builder: (context, state) => OrderSentScreen(
                          tableNumber: state.pathParameters['numero']!,
                          summary: state.extra! as OrderSentSummary,
                        ),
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
