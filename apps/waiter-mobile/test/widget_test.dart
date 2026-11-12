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
    testWidgets('abre no login e informa a conta de demonstração', (
      tester,
    ) async {
      await pumpApp(tester);

      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
      expect(find.textContaining('usuário garcom'), findsOneWidget);
    });

    testWidgets('pede usuário e senha quando estão vazios', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Informe usuário e senha.'), findsOneWidget);
    });

    testWidgets('informa credenciais incorretas e permanece no login', (
      tester,
    ) async {
      await pumpApp(tester);

      await signIn(tester, password: 'errada');

      expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
      expect(find.text('Qual é a mesa?'), findsNothing);
    });

    testWidgets('informa falha de comunicação', (tester) async {
      await pumpApp(tester, auth: _FailingAuthRepository());

      await signIn(tester);

      expect(
        find.text('Não foi possível entrar. Tente novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('entra na tela principal com o restaurante do usuário', (
      tester,
    ) async {
      await pumpApp(tester);

      await signIn(tester, username: 'garcom.praca');

      expect(find.text('Qual é a mesa?'), findsOneWidget);
      expect(find.text('Bar da Praça'), findsOneWidget);
    });

    testWidgets('sair volta ao login', (tester) async {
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

  group('navegação principal', () {
    testWidgets('troca entre as três abas', (tester) async {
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

  group('identificação da mesa', () {
    testWidgets('só libera o botão depois de digitar', (tester) async {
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

    testWidgets('apagar e limpar alteram o número', (tester) async {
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

    testWidgets('avisa quando a mesa não existe e permite corrigir', (
      tester,
    ) async {
      await pumpApp(tester);
      await signIn(tester);
      await typeTable(tester, '99');

      await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa 99'));
      await tester.pumpAndSettle();

      expect(find.text('A mesa 99 não existe.'), findsOneWidget);

      await typeTable(tester, '1');
      expect(find.text('A mesa 99 não existe.'), findsNothing);
    });

    testWidgets('informa falha na consulta da mesa', (tester) async {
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

    testWidgets('abre a mesa e, ao voltar, o teclado está limpo', (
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

  group('telas pequenas', () {
    testWidgets('login continua utilizável com o teclado do celular aberto', (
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

    testWidgets('login e teclado cabem em 320 x 568', (tester) async {
      await pumpApp(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);

      await signIn(tester);
      await typeTable(tester, '1234');

      expect(tester.takeException(), isNull);
      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });
  });
}
