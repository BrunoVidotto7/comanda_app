import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/app.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/core/clock.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';
import 'package:waiter_mobile/features/catalog/data/mock_catalog_repository.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/checks/domain/check_repository.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';
import 'package:waiter_mobile/features/tables/domain/table_repository.dart';

import 'app_actions.dart';

/// Monday, 6 p.m.: within the section hours of the mock menus.
DateTime fixedNow() => DateTime(2026, 11, 9, 18);

const phoneSize = Size(390, 844);

/// Opens the app on the login screen, with the mocks without delay and the
/// clock pinned.
///
/// Orders and checks share the same memory, as in the app. [checks] receives
/// the real check repository, to wrap or replace it. [loadDelay] delays the
/// menu and check queries.
Future<void> pumpApp(
  WidgetTester tester, {
  AuthRepository? auth,
  TableRepository? tables,
  CatalogRepository? catalog,
  OrderRepository? orders,
  CheckRepository Function(CheckRepository real)? checks,
  Duration loadDelay = Duration.zero,
  Size size = phoneSize,
  DateTime Function() clock = fixedNow,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final store = MockCheckStore(clock: clock);
  final realChecks = MockCheckRepository(store: store, delay: loadDelay);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock),
        authRepositoryProvider.overrideWithValue(
          auth ?? MockAuthRepository(delay: Duration.zero),
        ),
        tableRepositoryProvider.overrideWithValue(
          tables ?? MockTableRepository(delay: Duration.zero),
        ),
        catalogRepositoryProvider.overrideWithValue(
          catalog ?? MockCatalogRepository(delay: loadDelay),
        ),
        orderRepositoryProvider.overrideWithValue(
          orders ?? MockOrderRepository(store: store, delay: Duration.zero),
        ),
        checkRepositoryProvider.overrideWithValue(
          checks?.call(realChecks) ?? realChecks,
        ),
      ],
      child: const ComandaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Like [pumpApp], with [username] already signed in.
Future<void> pumpSignedIn(
  WidgetTester tester, {
  String username = 'garcom',
  CatalogRepository? catalog,
  OrderRepository? orders,
  CheckRepository Function(CheckRepository real)? checks,
  Size size = phoneSize,
  DateTime Function() clock = fixedNow,
}) async {
  await pumpApp(
    tester,
    catalog: catalog,
    orders: orders,
    checks: checks,
    size: size,
    clock: clock,
  );
  await signIn(tester, username: username);
}
