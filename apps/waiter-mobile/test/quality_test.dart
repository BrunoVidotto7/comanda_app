import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/app.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/core/clock.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/user_session.dart';
import 'package:waiter_mobile/features/catalog/data/mock_catalog_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/checks/domain/check_repository.dart';
import 'package:waiter_mobile/features/checks/domain/table_check.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';

class _CountingAuth implements AuthRepository {
  _CountingAuth(this._real);

  final AuthRepository _real;
  int calls = 0;

  @override
  Future<UserSession> signIn({
    required String username,
    required String password,
  }) {
    calls++;
    return _real.signIn(username: username, password: password);
  }

  @override
  Future<void> signOut() => _real.signOut();
}

class _PendingOrders implements OrderRepository {
  final completer = Completer<SubmittedOrder>();
  int calls = 0;

  @override
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  }) {
    calls++;
    return completer.future;
  }
}

class _PendingClose implements CheckRepository {
  _PendingClose(this._real);

  final CheckRepository _real;
  final completer = Completer<void>();
  int calls = 0;

  @override
  Future<List<TableCheck>> getOpenChecks({required String restaurantId}) =>
      _real.getOpenChecks(restaurantId: restaurantId);

  @override
  Future<TableCheck?> getCheck({
    required String restaurantId,
    required String tableNumber,
  }) => _real.getCheck(restaurantId: restaurantId, tableNumber: tableNumber);

  @override
  Future<void> closeCheck({
    required String restaurantId,
    required String tableNumber,
  }) {
    calls++;
    return completer.future;
  }
}

Future<void> _startApp(
  WidgetTester tester, {
  AuthRepository? auth,
  OrderRepository? orders,
  CheckRepository Function(CheckRepository real)? checks,
  Duration loadDelay = Duration.zero,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MockCheckStore(clock: () => DateTime(2026, 11, 9, 18));
  final realChecks = MockCheckRepository(store: store, delay: loadDelay);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          auth ?? MockAuthRepository(delay: Duration.zero),
        ),
        tableRepositoryProvider.overrideWithValue(
          MockTableRepository(delay: Duration.zero),
        ),
        catalogRepositoryProvider.overrideWithValue(
          MockCatalogRepository(delay: loadDelay),
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 9, 18)),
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

Future<void> _fillLogin(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('login-username')), 'garcom');
  await tester.enterText(find.byKey(const Key('login-password')), '1234');
}

Future<void> _signIn(WidgetTester tester) async {
  await _fillLogin(tester);
  await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
  await tester.pumpAndSettle();
}

Future<void> _openTable(WidgetTester tester, String number) async {
  for (final digit in number.split('')) {
    await tester.tap(find.widgetWithText(InkWell, digit));
    await tester.pump();
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa $number'));
  await tester.pumpAndSettle();
}

Future<void> _openItem(WidgetTester tester) async {
  await tester.tap(find.text('Adicionar itens'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('catalog-search')), '1001');
  await tester.pumpAndSettle();
  await tester.tap(find.text('Hambúrguer Clássico'));
  await tester.pumpAndSettle();
}

Future<void> _addItemAndReview(WidgetTester tester) async {
  await _openItem(tester);
  await tester.tap(find.byKey(const Key('item-submit')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Ver resumo'));
  await tester.pumpAndSettle();
}

Finder _nav(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _meetsGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Percorre as telas principais e executa [check] em cada uma.
Future<void> _visitAllScreens(
  WidgetTester tester,
  Future<void> Function(String screen) check,
) async {
  await check('login');
  await _signIn(tester);
  await check('teclado');

  await tester.tap(_nav('Mesas abertas'));
  await tester.pumpAndSettle();
  await check('mesas abertas');

  await tester.tap(_nav('Cardápio'));
  await tester.pumpAndSettle();
  await check('cardápio');
  await tester.tap(find.text('Hambúrguer Clássico'));
  await tester.pumpAndSettle();
  await check('cardápio expandido');

  await tester.tap(_nav('Mesa'));
  await tester.pumpAndSettle();
  await _openTable(tester, '9');
  await check('comanda');

  await tester.tap(find.text('Fechar comanda'));
  await tester.pumpAndSettle();
  await check('fechamento');
  await tester.tap(find.byTooltip('Voltar'));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Adicionar itens'));
  await tester.pumpAndSettle();
  await check('catálogo');
  await tester.tap(find.byTooltip('Voltar para a mesa'));
  await tester.pumpAndSettle();

  await _openItem(tester);
  await check('personalização');

  await tester.tap(find.byKey(const Key('item-submit')));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Ver resumo'));
  await tester.pumpAndSettle();
  await check('revisão');

  await tester.tap(find.text('Enviar para a cozinha'));
  await tester.pumpAndSettle();
  await check('confirmação');
  await tester.tap(find.text('Nova mesa'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('áreas de toque e contraste seguem as diretrizes', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _startApp(tester);

    await _visitAllScreens(tester, (_) => _meetsGuidelines(tester));

    handle.dispose();
  });

  for (final scale in [1.3, 1.6]) {
    testWidgets('telas aceitam texto ampliado em $scale vez', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _startApp(tester);

      await _visitAllScreens(tester, (screen) async {
        expect(tester.takeException(), isNull, reason: screen);
      });
    });
  }

  group('botão voltar do sistema', () {
    testWidgets('da confirmação vai ao teclado, não ao pedido enviado', (
      tester,
    ) async {
      await _startApp(tester);
      await _signIn(tester);
      await _openTable(tester, '12');
      await _addItemAndReview(tester);
      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });

    testWidgets('durante o envio não sai da revisão', (tester) async {
      final orders = _PendingOrders();
      await _startApp(tester, orders: orders);
      await _signIn(tester);
      await _openTable(tester, '12');
      await _addItemAndReview(tester);
      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(find.text('Mesa 12 · Novo pedido'), findsOneWidget);
    });
  });

  group('toques repetidos', () {
    testWidgets('login é enviado uma única vez', (tester) async {
      final auth = _CountingAuth(
        MockAuthRepository(delay: const Duration(milliseconds: 50)),
      );
      await _startApp(tester, auth: auth);
      await _fillLogin(tester);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(auth.calls, 1);
    });

    testWidgets('pedido é enviado uma única vez', (tester) async {
      final orders = _PendingOrders();
      await _startApp(tester, orders: orders);
      await _signIn(tester);
      await _openTable(tester, '12');
      await _addItemAndReview(tester);

      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(orders.calls, 1);
    });

    testWidgets('fechamento é enviado uma única vez', (tester) async {
      late _PendingClose checks;
      await _startApp(tester, checks: (real) => checks = _PendingClose(real));
      await _signIn(tester);
      await _openTable(tester, '9');
      await tester.tap(find.text('Fechar comanda'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(checks.calls, 1);
    });
  });

  group('sair da conta', () {
    testWidgets('pede confirmação e pode ser cancelado', (tester) async {
      await _startApp(tester);
      await _signIn(tester);

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      expect(find.textContaining('não enviados'), findsOneWidget);

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });
  });

  group('carregamento', () {
    const delay = Duration(milliseconds: 500);

    Future<void> expectSpinnerThenContent(
      WidgetTester tester,
      Finder content,
    ) async {
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(delay);
      await tester.pumpAndSettle();
      expect(content, findsOneWidget);
    }

    testWidgets('mesas abertas mostram indicador', (tester) async {
      await _startApp(tester, loadDelay: delay);
      await _signIn(tester);

      await tester.tap(_nav('Mesas abertas'));
      await expectSpinnerThenContent(tester, find.text('3 mesas'));
    });

    testWidgets('cardápio mostra indicador', (tester) async {
      await _startApp(tester, loadDelay: delay);
      await _signIn(tester);

      await tester.tap(_nav('Cardápio'));
      await expectSpinnerThenContent(tester, find.text('Hambúrguer Clássico'));
    });

    testWidgets('comanda mostra indicador', (tester) async {
      await _startApp(tester, loadDelay: delay);
      await _signIn(tester);
      for (final digit in ['9']) {
        await tester.tap(find.widgetWithText(InkWell, digit));
        await tester.pump();
      }
      await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa 9'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pump(delay);
      await tester.pumpAndSettle();
      expect(find.text('Comanda aberta'), findsOneWidget);
    });
  });
}
