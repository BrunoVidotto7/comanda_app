import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:waiter_mobile/app/app.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/core/clock.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/catalog/data/mock_catalog_repository.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/order/data/mock_order_repository.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';
import 'package:waiter_mobile/features/tables/data/mock_table_repository.dart';

class _FlakyCatalogRepository implements CatalogRepository {
  _FlakyCatalogRepository(this._real);

  final CatalogRepository _real;
  bool shouldFail = true;

  @override
  Future<CatalogMenu> getMenu({required String restaurantId}) => shouldFail
      ? Future.error(Exception('sem conexão'))
      : _real.getMenu(restaurantId: restaurantId);
}

class _FlakyOrderRepository implements OrderRepository {
  bool shouldFail = true;

  @override
  Future<SubmittedOrder> submitOrder({
    required String restaurantId,
    required String tableNumber,
    required List<OrderLine> lines,
  }) => shouldFail
      ? Future.error(Exception('sem conexão'))
      : Future.value(const SubmittedOrder(number: '9000'));
}

final _catalogRepository = MockCatalogRepository(delay: Duration.zero);

Future<void> _pumpApp(
  WidgetTester tester, {
  CatalogRepository? catalog,
  OrderRepository? orders,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MockCheckStore();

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
          catalog ?? _catalogRepository,
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 9, 18)),
        orderRepositoryProvider.overrideWithValue(
          orders ?? MockOrderRepository(store: store, delay: Duration.zero),
        ),
        checkRepositoryProvider.overrideWithValue(
          MockCheckRepository(store: store, delay: Duration.zero),
        ),
      ],
      child: const ComandaApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login-username')), 'garcom');
  await tester.enterText(find.byKey(const Key('login-password')), '1234');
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

Future<void> _openCatalog(WidgetTester tester, {String table = '12'}) async {
  await _openTable(tester, table);
  await tester.tap(find.text('Adicionar itens'));
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const Key('catalog-search')), query);
  await tester.pumpAndSettle();
}

Future<void> _openProduct(WidgetTester tester, String code, String name) async {
  await _search(tester, code);
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

Future<void> _addCurrentItem(WidgetTester tester) async {
  final cta = find.byKey(const Key('item-submit'));
  await tester.tap(cta);
  await tester.pumpAndSettle();
}

Future<void> _addClassic(WidgetTester tester) async {
  await _openProduct(tester, '1001', 'Hambúrguer Clássico');
  await _addCurrentItem(tester);
}

Future<void> _openReview(WidgetTester tester) async {
  await tester.tap(find.text('Ver resumo'));
  await tester.pumpAndSettle();
}

String _ctaLabel(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const Key('item-submit')),
        matching: find.byType(Text),
      ),
    )
    .data!;

void main() {
  group('cardápio', () {
    testWidgets('lista produtos com categoria, código e preço', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);

      expect(find.text('Mesa 12 · Adicionar itens'), findsOneWidget);
      expect(find.text('Hambúrgueres'), findsOneWidget);
      expect(find.text('1001'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
      expect(find.text('R\$ 9,50'), findsOneWidget);
    });

    testWidgets('busca por código e por nome sem acento', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);

      await _search(tester, '2010');
      expect(find.text('Chope'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsNothing);

      await _search(tester, 'classico');
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
    });

    testWidgets('informa quando a busca não encontra nada', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);

      await _search(tester, 'pizza');

      expect(
        find.text('Nenhum prato com esse nome ou código.'),
        findsOneWidget,
      );
    });

    testWidgets('produto esgotado aparece identificado e não abre', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _search(tester, '1006');

      expect(find.text('Esgotado'), findsOneWidget);
      await tester.tap(find.text('Bacon Supremo'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('catalog-search')), findsOneWidget);
    });

    testWidgets('mostra erro e recupera ao tentar novamente', (tester) async {
      final catalog = _FlakyCatalogRepository(_catalogRepository);
      await _pumpApp(tester, catalog: catalog);
      await _openCatalog(tester);

      expect(
        find.text('Não foi possível carregar o cardápio.'),
        findsOneWidget,
      );

      catalog.shouldFail = false;
      await tester.tap(find.text('Tentar novamente'));
      await tester.pumpAndSettle();

      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
    });
  });

  group('personalização', () {
    testWidgets('mostra preços e identifica adicional esgotado', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '1001', 'Hambúrguer Clássico');

      expect(find.text('Código 1001 · R\$ 9,50'), findsOneWidget);
      expect(find.text('+ R\$ 1,00'), findsOneWidget);
      expect(find.text('grátis'), findsOneWidget);
      expect(find.text('Esgotado'), findsOneWidget);
      expect(_ctaLabel(tester), 'Adicionar 1 ao pedido · R\$ 9,50');
    });

    testWidgets('retira ingrediente, soma adicional e leva à revisão', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '1001', 'Hambúrguer Clássico');

      await tester.tap(find.text('Tomate'));
      await tester.pump();
      expect(find.text('sem tomate'), findsOneWidget);

      await tester.tap(find.byTooltip('Mais Queijo extra'));
      await tester.pump();
      await tester.tap(find.byTooltip('Aumentar quantidade'));
      await tester.pump();
      expect(_ctaLabel(tester), 'Adicionar 2 ao pedido · R\$ 21,00');

      await _addCurrentItem(tester);
      expect(find.text('Novo pedido · 2 itens'), findsOneWidget);
      expect(find.text('R\$ 21,00'), findsOneWidget);

      await _openReview(tester);
      expect(find.text('sem Tomate · + Queijo extra'), findsOneWidget);
    });

    testWidgets('exige o molho depois de ativar a opção', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '1001', 'Hambúrguer Clássico');

      await tester.tap(find.text('Adicionar molho'));
      await tester.pump();

      expect(_ctaLabel(tester), 'Falta: Escolha o molho');
      final blocked = tester.widget<FilledButton>(
        find.byKey(const Key('item-submit')),
      );
      expect(blocked.onPressed, isNull);

      await tester.tap(find.text('Barbecue'));
      await tester.pump();

      expect(_ctaLabel(tester), 'Adicionar 1 ao pedido · R\$ 9,50');
    });

    testWidgets('produto com tamanho exige a escolha e usa o preço dela', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '2001', 'Refrigerante');

      expect(_ctaLabel(tester), 'Falta: Tamanho');

      await tester.tap(find.text('Grande'));
      await tester.pump();

      expect(_ctaLabel(tester), 'Adicionar 1 ao pedido · R\$ 3,20');
    });

    testWidgets('combo mostra escolha incluída e opção esgotada', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '3001', 'Combo Hambúrguer');

      expect(find.text('incluso'), findsWidgets);
      expect(find.text('Esgotado'), findsOneWidget);
      expect(_ctaLabel(tester), 'Falta: Escolha o hambúrguer');
    });

    testWidgets('observação aparece na revisão', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '1001', 'Hambúrguer Clássico');

      await tester.enterText(
        find.byKey(const Key('item-notes')),
        'Bem passado',
      );
      await tester.pump();
      await _addCurrentItem(tester);
      await _openReview(tester);

      expect(find.text('“Bem passado”'), findsOneWidget);
    });

    testWidgets('limpa a busca depois de adicionar', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);

      await _addClassic(tester);

      final field = tester.widget<TextField>(
        find.byKey(const Key('catalog-search')),
      );
      expect(field.controller!.text, isEmpty);
    });
  });

  group('revisão', () {
    testWidgets('altera a quantidade e atualiza o total', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _addClassic(tester);
      await _openReview(tester);

      await tester.tap(find.byTooltip('Mais Hambúrguer Clássico'));
      await tester.pump();

      expect(find.text('R\$ 19,00'), findsNWidgets(2));
    });

    testWidgets('edita o item mantendo as escolhas', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _openProduct(tester, '1001', 'Hambúrguer Clássico');
      await tester.tap(find.text('Tomate'));
      await tester.pump();
      await _addCurrentItem(tester);
      await _openReview(tester);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(find.text('sem tomate'), findsOneWidget);
      expect(_ctaLabel(tester), 'Salvar alterações · R\$ 9,50');

      await tester.tap(find.text('Alface'));

      await tester.pump();
      await _addCurrentItem(tester);

      expect(find.text('Mesa 12 · Novo pedido'), findsOneWidget);
      expect(find.text('sem Alface · sem Tomate'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
    });

    testWidgets('remove e desfaz a remoção', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _addClassic(tester);
      await _openReview(tester);

      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(find.text('Nenhum item no pedido'), findsOneWidget);

      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();

      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
    });

    testWidgets('adicionar mais itens volta ao cardápio', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _addClassic(tester);
      await _openReview(tester);

      await tester.tap(find.text('Adicionar mais itens'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('catalog-search')), findsOneWidget);
      expect(find.text('Novo pedido · 1 item'), findsOneWidget);
    });
  });

  group('envio', () {
    testWidgets('confirma com mesa, número e resumo, e limpa o pedido', (
      tester,
    ) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _addClassic(tester);
      await _openReview(tester);

      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pumpAndSettle();

      expect(find.text('Pedido enviado para a cozinha!'), findsOneWidget);
      expect(find.text('Mesa 12 · 1 item · R\$ 9,50'), findsOneWidget);
      expect(find.text('4521'), findsOneWidget);

      await tester.tap(find.text('Nova mesa'));
      await tester.pumpAndSettle();
      expect(find.text('Qual é a mesa?'), findsOneWidget);

      await _openTable(tester, '12');
      expect(find.text('Adicionar itens'), findsOneWidget);
    });

    testWidgets('em caso de falha, mantém o pedido e permite reenviar', (
      tester,
    ) async {
      final orders = _FlakyOrderRepository();
      await _pumpApp(tester, orders: orders);
      await _openCatalog(tester);
      await _addClassic(tester);
      await _openReview(tester);

      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível enviar o pedido. Tente novamente.'),
        findsOneWidget,
      );
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);

      orders.shouldFail = false;
      await tester.tap(find.text('Enviar para a cozinha'));
      await tester.pumpAndSettle();

      expect(find.text('9000'), findsOneWidget);
      await tester.tap(find.text('Nova mesa'));
      await tester.pumpAndSettle();
    });
  });

  group('rascunho', () {
    testWidgets('fica separado por mesa e continua ao voltar', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _addClassic(tester);

      await tester.tap(find.byTooltip('Voltar para a mesa'));
      await tester.pumpAndSettle();
      expect(find.text('Continuar pedido · 1 item'), findsOneWidget);

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();
      await _openTable(tester, '7');
      expect(find.text('Adicionar itens'), findsOneWidget);

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();
      await _openTable(tester, '12');
      expect(find.text('Continuar pedido · 1 item'), findsOneWidget);
    });

    testWidgets('é descartado ao sair da conta', (tester) async {
      await _pumpApp(tester);
      await _openCatalog(tester);
      await _addClassic(tester);
      await tester.tap(find.byTooltip('Voltar para a mesa'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sair'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Sair'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login-username')), 'garcom');
      await tester.enterText(find.byKey(const Key('login-password')), '1234');
      await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
      await tester.pumpAndSettle();
      await _openTable(tester, '12');

      expect(find.text('Adicionar itens'), findsOneWidget);
    });
  });

  group('rotas sem dados de navegação', () {
    void goTo(WidgetTester tester, String location) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

    testWidgets('produto sem item volta ao cardápio da mesa', (tester) async {
      await _pumpApp(tester);

      goTo(tester, '/mesa/12/itens/produto');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Mesa 12 · Adicionar itens'), findsOneWidget);
    });

    testWidgets('confirmação sem pedido volta à mesa', (tester) async {
      await _pumpApp(tester);

      goTo(tester, '/mesa/12/enviado');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Pedido enviado para a cozinha!'), findsNothing);
      expect(find.text('Mesa 12'), findsOneWidget);
    });
  });

  group('telas pequenas', () {
    testWidgets('fluxo completo cabe em 320 x 568', (tester) async {
      await _pumpApp(tester, size: const Size(320, 568));
      await _openCatalog(tester);
      expect(tester.takeException(), isNull);

      await _openProduct(tester, '1001', 'Hambúrguer Clássico');
      expect(tester.takeException(), isNull);

      await _addCurrentItem(tester);
      await _openReview(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Enviar para a cozinha'), findsOneWidget);
    });
  });
}
