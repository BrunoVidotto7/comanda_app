import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/user_session.dart';
import 'package:waiter_mobile/features/checks/domain/check_repository.dart';
import 'package:waiter_mobile/features/checks/domain/table_check.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';

import 'helpers/app_actions.dart';
import 'helpers/app_harness.dart';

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

Future<void> _openItem(WidgetTester tester) async {
  await openCatalog(tester);
  await openProduct(tester, '1001', 'Hambúrguer Clássico');
}

Future<void> _addItemAndReview(WidgetTester tester) async {
  await _openItem(tester);
  await submitItem(tester);
  await openReview(tester);
}

Future<void> _meetsGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// Goes through the main screens and runs [check] on each one.
Future<void> _visitAllScreens(
  WidgetTester tester,
  Future<void> Function(String screen) check,
) async {
  await check('login');
  await signIn(tester);
  await check('teclado');

  await tester.tap(navItem('Mesas abertas'));
  await tester.pumpAndSettle();
  await check('mesas abertas');

  await tester.tap(navItem('Cardápio'));
  await tester.pumpAndSettle();
  await check('cardápio');
  await tester.tap(find.text('Hambúrguer Clássico'));
  await tester.pumpAndSettle();
  await check('cardápio expandido');

  await tester.tap(navItem('Mesa'));
  await tester.pumpAndSettle();
  await openTable(tester, '9');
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
  testWidgets('tap targets and contrast follow the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);

    await _visitAllScreens(tester, (_) => _meetsGuidelines(tester));

    handle.dispose();
  });

  for (final scale in [1.3, 1.6]) {
    testWidgets('screens accept text scaled ${scale}x', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester);

      await _visitAllScreens(tester, (screen) async {
        expect(tester.takeException(), isNull, reason: screen);
      });
    });
  }

  group('system back button', () {
    testWidgets(
      'from the confirmation goes to the keypad, not to the sent order',
      (tester) async {
        await pumpApp(tester);
        await signIn(tester);
        await openTable(tester, '12');
        await _addItemAndReview(tester);
        await tester.tap(find.text('Enviar para a cozinha'));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(find.text('Qual é a mesa?'), findsOneWidget);
      },
    );

    testWidgets('does not leave the review during submission', (tester) async {
      final orders = _PendingOrders();
      await pumpApp(tester, orders: orders);
      await signIn(tester);
      await openTable(tester, '12');
      await _addItemAndReview(tester);
      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(find.text('Mesa 12 · Novo pedido'), findsOneWidget);
    });
  });

  group('repeated taps', () {
    testWidgets('login is submitted only once', (tester) async {
      final auth = _CountingAuth(
        MockAuthRepository(delay: const Duration(milliseconds: 50)),
      );
      await pumpApp(tester, auth: auth);
      await fillLogin(tester);

      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(auth.calls, 1);
    });

    testWidgets('the order is submitted only once', (tester) async {
      final orders = _PendingOrders();
      await pumpApp(tester, orders: orders);
      await signIn(tester);
      await openTable(tester, '12');
      await _addItemAndReview(tester);

      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(orders.calls, 1);
    });

    testWidgets('closing is submitted only once', (tester) async {
      late _PendingClose checks;
      await pumpApp(tester, checks: (real) => checks = _PendingClose(real));
      await signIn(tester);
      await openTable(tester, '9');
      await tester.tap(find.text('Fechar comanda'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(checks.calls, 1);
    });
  });

  group('signing out', () {
    testWidgets('asks for confirmation and can be canceled', (tester) async {
      await pumpApp(tester);
      await signIn(tester);

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      expect(find.textContaining('não enviados'), findsOneWidget);

      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });
  });

  group('loading', () {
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

    testWidgets('open tables show an indicator', (tester) async {
      await pumpApp(tester, loadDelay: delay);
      await signIn(tester);

      await tester.tap(navItem('Mesas abertas'));
      await expectSpinnerThenContent(tester, find.text('3 mesas'));
    });

    testWidgets('the menu shows an indicator', (tester) async {
      await pumpApp(tester, loadDelay: delay);
      await signIn(tester);

      await tester.tap(navItem('Cardápio'));
      await expectSpinnerThenContent(tester, find.text('Hambúrguer Clássico'));
    });

    testWidgets('the check shows an indicator', (tester) async {
      await pumpApp(tester, loadDelay: delay);
      await signIn(tester);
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
