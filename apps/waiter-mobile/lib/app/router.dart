import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/session_controller.dart';
import '../features/tables/presentation/table_entry_screen.dart';
import '../features/tables/presentation/table_screen.dart';
import 'auth_redirect.dart';
import 'main_shell.dart';
import 'pending_tab_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => sessionChanges.value++);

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
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.openTables,
                builder: (context, state) =>
                    const PendingTabScreen(title: 'Mesas abertas'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.menu,
                builder: (context, state) =>
                    const PendingTabScreen(title: 'Cardápio'),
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
