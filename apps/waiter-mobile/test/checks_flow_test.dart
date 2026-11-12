import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/app.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/core/clock.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/catalog/data/mock_catalog_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/checks/domain/check_repository.dart';
import 'package:waiter_mobile/features/checks/domain/table_check.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';

class _FlakyCheckRepository implements CheckRepository {
  _FlakyCheckRepository(this._real);

  final CheckRepository _real;
  bool failReads = false;
  bool failClose = false;

  Future<T> _guard<T>(bool fail, Future<T> Function() action) =>
      fail ? Future.error(Exception('sem conexão')) : action();

  @override
  Future<List<TableCheck>> getOpenChecks({required String restaurantId}) =>
      _guard(failReads, () => _real.getOpenChecks(restaurantId: restaurantId));

  @override
  Future<TableCheck?> getCheck({
    required String restaurantId,
    required String tableNumber,
  }) => _guard(
    failReads,
    () => _real.getCheck(restaurantId: restaurantId, tableNumber: tableNumber),
  );

  @override
  Future<void> closeCheck({
    required String restaurantId,
    required String tableNumber,
  }) => _guard(
    failClose,
    () =>
        _real.closeCheck(restaurantId: restaurantId, tableNumber: tableNumber),
  );
}

_FlakyCheckRepository _flaky() => _FlakyCheckRepository(
  MockCheckRepository(store: _newStore(), delay: Duration.zero),
);

MockCheckStore _newStore() =>
    MockCheckStore(clock: () => DateTime(2026, 11, 9, 18));

Future<void> _signIn(WidgetTester tester, String username) async {
  await tester.enterText(find.byKey(const Key('login-username')), username);
  await tester.enterText(find.byKey(const Key('login-password')), '1234');
  await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
  await tester.pumpAndSettle();
}

Future<void> _pumpApp(
  WidgetTester tester, {
  CheckRepository? checks,
  String username = 'garcom',
  Size size = const Size(390, 844),
  DateTime Function()? clock,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = _newStore();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          MockAuthRepository(delay: Duration.zero),
        ),
        tableRepositoryProvider.overrideWithValue(
          MockTableRepository(delay: Duration.zero),
        ),
        catalogRepositoryProvider.overrideWithValue(
          MockCatalogRepository(delay: Duration.zero),
        ),
        clockProvider.overrideWithValue(
          clock ?? () => DateTime(2026, 11, 9, 18),
        ),
        orderRepositoryProvider.overrideWithValue(
          MockOrderRepository(store: store, delay: Duration.zero),
        ),
        checkRepositoryProvider.overrideWithValue(
          checks ?? MockCheckRepository(store: store, delay: Duration.zero),
        ),
      ],
      child: const ComandaApp(),
    ),
  );
  await tester.pumpAndSettle();
  await _signIn(tester, username);
}

Finder _navItem(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(_navItem(label));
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

Future<void> _addClassic(WidgetTester tester) async {
  await tester.tap(find.text('Adicionar itens'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('catalog-search')), '1001');
  await tester.pumpAndSettle();
  await tester.tap(find.text('Hambúrguer Clássico'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('item-submit')));
  await tester.pumpAndSettle();
}

Future<void> _sendDraft(WidgetTester tester) async {
  await tester.tap(find.text('Ver resumo'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Enviar para a cozinha'));
  await tester.pumpAndSettle();
}

void main() {
  group('mesas abertas', () {
    testWidgets('lista as comandas com total, origem, itens e horário', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Mesas abertas');

      expect(find.text('3 mesas'), findsOneWidget);
      expect(find.text('R\$ 28,20'), findsOneWidget);
      expect(find.text('3 itens · desde 17:08'), findsOneWidget);
      expect(find.text('Caixa'), findsNWidgets(2));
      expect(find.text('App'), findsOneWidget);
      expect(find.textContaining('Atualizado às'), findsOneWidget);
    });

    testWidgets('filtra pela origem da comanda', (tester) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Mesas abertas');

      await tester.tap(find.text('Pelo app'));
      await tester.pumpAndSettle();

      expect(find.text('R\$ 13,70'), findsOneWidget);
      expect(find.text('R\$ 28,20'), findsNothing);

      await tester.tap(find.text('Pelo caixa'));
      await tester.pumpAndSettle();

      expect(find.text('R\$ 13,70'), findsNothing);
      expect(find.text('R\$ 28,20'), findsOneWidget);
    });

    testWidgets('busca pela mesa e informa quando não encontra', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Mesas abertas');

      await tester.enterText(find.byKey(const Key('open-tables-search')), '15');
      await tester.pumpAndSettle();
      expect(find.text('R\$ 12,95'), findsOneWidget);
      expect(find.text('R\$ 28,20'), findsNothing);

      await tester.enterText(find.byKey(const Key('open-tables-search')), '77');
      await tester.pumpAndSettle();
      expect(find.text('Nenhuma mesa aberta encontrada.'), findsOneWidget);
    });

    testWidgets('mostra erro e recupera ao tentar novamente', (tester) async {
      final checks = _flaky()..failReads = true;
      await _pumpApp(tester, checks: checks);
      await _openTab(tester, 'Mesas abertas');

      expect(find.text('Não foi possível carregar as mesas.'), findsOneWidget);

      checks.failReads = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('3 mesas'), findsOneWidget);
    });

    testWidgets('abre a comanda e volta para a lista', (tester) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Mesas abertas');

      await tester.tap(find.text('R\$ 13,70'));
      await tester.pumpAndSettle();

      expect(find.text('Mesa 9'), findsOneWidget);
      expect(find.text('Comanda aberta'), findsOneWidget);
      expect(find.text('sem Tomate · + Queijo extra'), findsOneWidget);
      expect(find.text('“Bem passado”'), findsOneWidget);
      expect(find.text('Total da comanda'), findsOneWidget);

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();

      expect(find.text('3 mesas'), findsOneWidget);
    });
  });

  group('comanda da mesa', () {
    testWidgets('mesa sem comanda não oferece fechamento', (tester) async {
      await _pumpApp(tester);
      await _openTable(tester, '12');

      expect(find.text('Nenhum pedido nesta mesa'), findsOneWidget);
      expect(find.text('Sem pedidos'), findsOneWidget);
      expect(find.text('Fechar comanda'), findsNothing);
    });

    testWidgets('mostra erro e recupera ao tentar novamente', (tester) async {
      final checks = _flaky()..failReads = true;
      await _pumpApp(tester, checks: checks);
      await _openTable(tester, '9');

      expect(find.text('Não foi possível carregar a comanda.'), findsOneWidget);

      checks.failReads = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Comanda aberta'), findsOneWidget);
    });

    testWidgets('pedido enviado aparece na comanda e nas mesas abertas', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openTable(tester, '12');
      await _addClassic(tester);
      await _sendDraft(tester);

      await tester.tap(find.text('Ver comanda da mesa 12'));
      await tester.pumpAndSettle();

      expect(find.text('Comanda aberta'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
      expect(find.text('R\$ 9,50'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();
      await _openTab(tester, 'Mesas abertas');

      expect(find.text('4 mesas'), findsOneWidget);
    });

    testWidgets('novo pedido soma na comanda já aberta', (tester) async {
      await _pumpApp(tester);
      await _openTable(tester, '9');
      await _addClassic(tester);
      await _sendDraft(tester);

      await tester.tap(find.text('Ver comanda da mesa 9'));
      await tester.pumpAndSettle();

      expect(find.text('R\$ 23,20'), findsOneWidget);
    });
  });

  group('fechamento', () {
    Future<void> openClose(WidgetTester tester) async {
      await _openTable(tester, '9');
      await tester.tap(find.text('Fechar comanda'));
      await tester.pumpAndSettle();
    }

    testWidgets('confere o consumo antes de confirmar', (tester) async {
      await _pumpApp(tester);
      await openClose(tester);

      expect(find.text('Fechar comanda · Mesa 9'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
      expect(find.text('Refrigerante'), findsOneWidget);
      expect(find.text('R\$ 13,70'), findsOneWidget);
      expect(find.textContaining('forma de pagamento'), findsOneWidget);
      expect(find.text('Confirmar fechamento'), findsOneWidget);
    });

    testWidgets('fecha e retira a mesa da lista', (tester) async {
      await _pumpApp(tester);
      await openClose(tester);

      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pumpAndSettle();

      expect(find.text('Comanda da mesa 9 fechada'), findsOneWidget);
      expect(find.text('2 mesas'), findsOneWidget);
      expect(find.text('R\$ 13,70'), findsNothing);
    });

    testWidgets('em caso de falha, mantém a tela e permite repetir', (
      tester,
    ) async {
      final checks = _flaky()..failClose = true;
      await _pumpApp(tester, checks: checks);
      await openClose(tester);

      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível fechar a comanda. Tente novamente.'),
        findsOneWidget,
      );

      checks.failClose = false;
      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pumpAndSettle();

      expect(find.text('Comanda da mesa 9 fechada'), findsOneWidget);
    });

    testWidgets('avisa e descarta itens ainda não enviados', (tester) async {
      await _pumpApp(tester);
      await _openTable(tester, '9');
      await _addClassic(tester);
      await tester.tap(find.byTooltip('Voltar para a mesa'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fechar comanda'));
      await tester.pumpAndSettle();

      expect(find.textContaining('1 item não enviado'), findsOneWidget);

      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await _openTab(tester, 'Mesa');
      await _openTable(tester, '9');

      expect(find.text('Adicionar itens'), findsOneWidget);
      expect(find.text('Nenhum pedido nesta mesa'), findsOneWidget);
    });

    testWidgets('o caixa também fecha comanda', (tester) async {
      await _pumpApp(tester, username: 'caixa');
      await openClose(tester);

      await tester.tap(find.text('Confirmar fechamento'));
      await tester.pumpAndSettle();

      expect(find.text('Comanda da mesa 9 fechada'), findsOneWidget);
    });
  });

  group('cardápio para consulta', () {
    testWidgets('não oferece lançamento de itens', (tester) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Cardápio');

      expect(find.text('só consulta'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsNothing);
    });

    testWidgets('busca por código', (tester) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Cardápio');

      await tester.enterText(find.byKey(const Key('menu-search')), '2010');
      await tester.pumpAndSettle();

      expect(find.text('Chope'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsNothing);
    });

    testWidgets('filtra por categoria', (tester) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Cardápio');

      await tester.ensureVisible(find.widgetWithText(InkWell, 'Bebidas'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(InkWell, 'Bebidas'));
      await tester.pumpAndSettle();

      expect(find.text('Limonada com Hortelã'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsNothing);
    });

    testWidgets('expande descrição, opções e disponibilidade', (tester) async {
      await _pumpApp(tester);
      await _openTab(tester, 'Cardápio');

      await tester.tap(find.text('Hambúrguer Clássico'));
      await tester.pumpAndSettle();

      expect(
        find.text('Carne bovina, alface, tomate e molho da casa'),
        findsOneWidget,
      );
      expect(find.text('Queijo extra'), findsOneWidget);
      expect(find.text('+ R\$ 1,00'), findsOneWidget);
      expect(find.text('Barbecue'), findsOneWidget);
      expect(find.text('Esgotado'), findsWidgets);

      await tester.tap(find.text('Hambúrguer Clássico'));
      await tester.pumpAndSettle();

      expect(find.text('Queijo extra'), findsNothing);
    });

    testWidgets('esconde a seção quando o horário dela termina', (
      tester,
    ) async {
      var now = DateTime(2026, 11, 9, 19, 59);
      await _pumpApp(tester, username: 'garcom.praca', clock: () => now);
      await _openTab(tester, 'Cardápio');
      expect(find.text('Happy Hour'), findsWidgets);

      now = DateTime(2026, 11, 9, 20);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();

      expect(find.text('Happy Hour'), findsNothing);
      expect(find.text('Drinks'), findsWidgets);
    });

    testWidgets('produto continua aberto quando o cardápio é refeito', (
      tester,
    ) async {
      var now = DateTime(2026, 11, 9, 18);
      await _pumpApp(tester, clock: () => now);
      await _openTab(tester, 'Cardápio');
      await tester.tap(find.text('Hambúrguer Clássico'));
      await tester.pumpAndSettle();
      expect(find.text('Queijo extra'), findsOneWidget);

      now = DateTime(2026, 11, 9, 18, 1);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();

      expect(find.text('Queijo extra'), findsOneWidget);
    });
  });

  group('telas pequenas', () {
    testWidgets('mesas, comanda e fechamento cabem em 320 x 568', (
      tester,
    ) async {
      await _pumpApp(tester, size: const Size(320, 568));
      await _openTab(tester, 'Mesas abertas');
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byKey(const Key('open-tables-search')), '9');
      await tester.pumpAndSettle();
      await tester.tap(find.text('R\$ 13,70'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Fechar comanda'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Confirmar fechamento'), findsOneWidget);

      await tester.tap(find.byTooltip('Voltar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();
      await _openTab(tester, 'Cardápio');
      expect(tester.takeException(), isNull);
    });
  });
}
