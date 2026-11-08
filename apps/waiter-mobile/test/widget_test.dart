import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/app.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/auth_repository.dart';
import 'package:waiter_mobile/features/auth/domain/user_session.dart';
import 'package:waiter_mobile/features/catalog/data/mock_catalog_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';
import 'package:waiter_mobile/features/tables/domain/table_repository.dart';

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

Future<void> _pumpApp(
  WidgetTester tester, {
  AuthRepository? auth,
  TableRepository? tables,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          auth ?? MockAuthRepository(delay: Duration.zero),
        ),
        tableRepositoryProvider.overrideWithValue(
          tables ?? MockTableRepository(delay: Duration.zero),
        ),
        checkRepositoryProvider.overrideWithValue(
          MockCheckRepository(store: MockCheckStore(), delay: Duration.zero),
        ),
        catalogRepositoryProvider.overrideWithValue(
          MockCatalogRepository(delay: Duration.zero),
        ),
      ],
      child: const ComandaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _signIn(
  WidgetTester tester, {
  String username = 'garcom',
  String password = '1234',
}) async {
  await tester.enterText(find.byKey(const Key('login-username')), username);
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
  await tester.pumpAndSettle();
}

Future<void> _typeTable(WidgetTester tester, String number) async {
  for (final digit in number.split('')) {
    await tester.tap(find.widgetWithText(InkWell, digit));
    await tester.pump();
  }
}

void main() {
  group('login', () {
    testWidgets('abre no login e informa a conta de demonstração', (
      tester,
    ) async {
      await _pumpApp(tester);

      expect(find.widgetWithText(FilledButton, 'Entrar'), findsOneWidget);
      expect(find.textContaining('usuário garcom'), findsOneWidget);
    });

    testWidgets('pede usuário e senha quando estão vazios', (tester) async {
      await _pumpApp(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Informe usuário e senha.'), findsOneWidget);
    });

    testWidgets('informa credenciais incorretas e permanece no login', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _signIn(tester, password: 'errada');

      expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
      expect(find.text('Qual é a mesa?'), findsNothing);
    });

    testWidgets('informa falha de comunicação', (tester) async {
      await _pumpApp(tester, auth: _FailingAuthRepository());

      await _signIn(tester);

      expect(
        find.text('Não foi possível entrar. Tente novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('entra na tela principal com o restaurante do usuário', (
      tester,
    ) async {
      await _pumpApp(tester);

      await _signIn(tester, username: 'garcom.praca');

      expect(find.text('Qual é a mesa?'), findsOneWidget);
      expect(find.text('Bar da Praça'), findsOneWidget);
    });

    testWidgets('sair volta ao login', (tester) async {
      await _pumpApp(tester);
      await _signIn(tester);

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
      await _pumpApp(tester);
      await _signIn(tester);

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
      await _pumpApp(tester);
      await _signIn(tester);

      final disabled = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Digite o número da mesa'),
      );
      expect(disabled.onPressed, isNull);

      await _typeTable(tester, '12');

      expect(
        find.widgetWithText(FilledButton, 'Abrir mesa 12'),
        findsOneWidget,
      );
    });

    testWidgets('apagar e limpar alteram o número', (tester) async {
      await _pumpApp(tester);
      await _signIn(tester);
      await _typeTable(tester, '123');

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
      await _pumpApp(tester);
      await _signIn(tester);
      await _typeTable(tester, '99');

      await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa 99'));
      await tester.pumpAndSettle();

      expect(find.text('A mesa 99 não existe.'), findsOneWidget);

      await _typeTable(tester, '1');
      expect(find.text('A mesa 99 não existe.'), findsNothing);
    });

    testWidgets('informa falha na consulta da mesa', (tester) async {
      await _pumpApp(tester, tables: _FailingTableRepository());
      await _signIn(tester);
      await _typeTable(tester, '12');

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
      await _pumpApp(tester);
      await _signIn(tester);
      await _typeTable(tester, '12');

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
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.reset);

      await _pumpApp(tester);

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
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await _pumpApp(tester);
      expect(tester.takeException(), isNull);

      await _signIn(tester);
      await _typeTable(tester, '1234');

      expect(tester.takeException(), isNull);
      expect(find.text('Qual é a mesa?'), findsOneWidget);
    });
  });
}
