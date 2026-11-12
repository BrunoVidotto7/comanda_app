import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/user_session.dart';
import 'package:waiter_mobile/features/tables/domain/table_repository.dart';

import 'helpers/app_actions.dart';
import 'helpers/app_harness.dart';

class _FailingAuthRepository implements AuthRepository {
  @override
  Future<UserSession> signIn({
    required String username,
    required String password,
  }) => Future.error(Exception('sem conexão'));

  @override
  Future<void> signOut() async {}
}

class _FailingTableRepository implements TableRepository {
  @override
  Future<bool> tableExists({
    required String restaurantId,
    required String number,
  }) => Future.error(Exception('sem conexão'));
}

void main() {
  group('login', () {
    testWidgets('opens on login and shows the demo account', (tester) async {
      await pumpApp(tester);

      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
      expect(find.textContaining('usuário garcom'), findsOneWidget);
    });

    testWidgets('asks for username and password when they are empty', (
      tester,
    ) async {
      await pumpApp(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Informe usuário e senha.'), findsOneWidget);
    });

    testWidgets('reports wrong credentials and stays on login', (tester) async {
      await pumpApp(tester);

      await signIn(tester, password: 'errada');

      expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
      expect(find.text('Qual é a mesa?'), findsNothing);
    });

    testWidgets('reports a communication failure', (tester) async {
      await pumpApp(tester, auth: _FailingAuthRepository());

      await signIn(tester);

      expect(
        find.text('Não foi possível entrar. Tente novamente.'),
        findsOneWidget,
      );
    });

    testWidgets("enters the home screen with the user's restaurant", (
      tester,
    ) async {
      await pumpApp(tester);

      await signIn(tester, username: 'garcom.praca');

      expect(find.text('Qual é a mesa?'), findsOneWidget);
      expect(find.text('Bar da Praça'), findsOneWidget);
    });

    testWidgets('signing out goes back to login', (tester) async {
      await pumpApp(tester);
      await signIn(tester);

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Sair'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
    });
  });

  group('main navigation', () {
    testWidgets('switches between the three tabs', (tester) async {
      await pumpApp(tester);
      await signIn(tester);

      await tester.tap(find.text('Mesas abertas'));
      await tester.pumpAndSettle();
      expect(find.text('3 mesas'), findsOneWidget);

      await tester.tap(find.text('Cardápio'));
      await tester.pumpAndSettle();
      expect(find.text('só consulta'), findsOneWidget);

      await tester.tap(find.text('Mesa'));
      await tester.pumpAndSettle();
      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });
  });

  group('table identification', () {
    testWidgets('only enables the button after typing', (tester) async {
      await pumpApp(tester);
      await signIn(tester);

      final disabled = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Digite o número da mesa'),
      );
      expect(disabled.onPressed, isNull);

      await typeTable(tester, '12');

      expect(
        find.widgetWithText(FilledButton, 'Abrir mesa 12'),
        findsOneWidget,
      );
    });

    testWidgets('delete and clear change the number', (tester) async {
      await pumpApp(tester);
      await signIn(tester);
      await typeTable(tester, '123');

      await tester.tap(find.bySemanticsLabel('Apagar último dígito'));
      await tester.pump();
      expect(
        find.widgetWithText(FilledButton, 'Abrir mesa 12'),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsLabel('Limpar número'));
      await tester.pump();
      expect(
        find.widgetWithText(FilledButton, 'Digite o número da mesa'),
        findsOneWidget,
      );
    });

    testWidgets(
      'warns when the table does not exist and allows correcting it',
      (tester) async {
        await pumpApp(tester);
        await signIn(tester);
        await typeTable(tester, '99');

        await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa 99'));
        await tester.pumpAndSettle();

        expect(find.text('A mesa 99 não existe.'), findsOneWidget);

        await typeTable(tester, '1');
        expect(find.text('A mesa 99 não existe.'), findsNothing);
      },
    );

    testWidgets('reports a failure in the table query', (tester) async {
      await pumpApp(tester, tables: _FailingTableRepository());
      await signIn(tester);
      await typeTable(tester, '12');

      await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa 12'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível consultar a mesa. Tente novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('opens the table and, when going back, the keypad is cleared', (
      tester,
    ) async {
      await pumpApp(tester);
      await signIn(tester);
      await typeTable(tester, '12');

      await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa 12'));
      await tester.pumpAndSettle();

      expect(find.text('Mesa 12'), findsOneWidget);
      expect(find.text('Nenhum pedido nesta mesa'), findsOneWidget);

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(FilledButton, 'Digite o número da mesa'),
        findsOneWidget,
      );
    });
  });

  group('small screens', () {
    testWidgets('login stays usable with the phone keyboard open', (
      tester,
    ) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.reset);

      await pumpApp(tester, size: const Size(360, 640));

      expect(tester.takeException(), isNull);
      await tester.enterText(find.byKey(const Key('login-password')), '1234');
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(FilledButton, 'Entrar').hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('login and keypad fit in 320 x 568', (tester) async {
      await pumpApp(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);

      await signIn(tester);
      await typeTable(tester, '1234');

      expect(tester.takeException(), isNull);
      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });
  });
}
