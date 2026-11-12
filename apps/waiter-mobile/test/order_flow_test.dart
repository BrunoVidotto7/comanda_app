import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:waiter_mobile/features/catalog/data/mock_catalog_repository.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog_repository.dart';
import 'package:waiter_mobile/features/order/domain/order_draft.dart';
import 'package:waiter_mobile/features/order/domain/order_repository.dart';

import 'helpers/app_actions.dart';
import 'helpers/app_harness.dart';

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

/// Opens the table and its menu.
Future<void> _openTableCatalog(
  WidgetTester tester, {
  String table = '12',
}) async {
  await openTable(tester, table);
  await openCatalog(tester);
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
  group('menu', () {
    testWidgets('lists products with category, code and price', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);

      expect(find.text('Mesa 12 · Adicionar itens'), findsOneWidget);
      expect(find.text('Hambúrgueres'), findsOneWidget);
      expect(find.text('1001'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
      expect(find.text('R\$ 9,50'), findsOneWidget);
    });

    testWidgets('searches by code and by name without accents', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);

      await searchCatalog(tester, '2010');
      expect(find.text('Chope'), findsOneWidget);
      expect(find.text('Hambúrguer Clássico'), findsNothing);

      await searchCatalog(tester, 'classico');
      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
    });

    testWidgets('reports when the search finds nothing', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);

      await searchCatalog(tester, 'pizza');

      expect(
        find.text('Nenhum prato com esse nome ou código.'),
        findsOneWidget,
      );
    });

    testWidgets('a sold-out product is marked and does not open', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await searchCatalog(tester, '1006');

      expect(find.text('Esgotado'), findsOneWidget);
      await tester.tap(find.text('Bacon Supremo'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('catalog-search')), findsOneWidget);
    });

    testWidgets('shows an error and recovers on retry', (tester) async {
      final catalog = _FlakyCatalogRepository(
        MockCatalogRepository(delay: Duration.zero),
      );
      await pumpSignedIn(tester, catalog: catalog);
      await _openTableCatalog(tester);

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

  group('customization', () {
    testWidgets('shows prices and marks a sold-out add-on', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await openProduct(tester, '1001', 'Hambúrguer Clássico');

      expect(find.text('Código 1001 · R\$ 9,50'), findsOneWidget);
      expect(find.text('+ R\$ 1,00'), findsOneWidget);
      expect(find.text('grátis'), findsOneWidget);
      expect(find.text('Esgotado'), findsOneWidget);
      expect(_ctaLabel(tester), 'Adicionar 1 ao pedido · R\$ 9,50');
    });

    testWidgets(
      'removes an ingredient, adds an add-on and goes to the review',
      (tester) async {
        await pumpSignedIn(tester);
        await _openTableCatalog(tester);
        await openProduct(tester, '1001', 'Hambúrguer Clássico');

        await tester.tap(find.text('Tomate'));
        await tester.pump();
        expect(find.text('sem tomate'), findsOneWidget);

        await tester.tap(find.byTooltip('Mais Queijo extra'));
        await tester.pump();
        await tester.tap(find.byTooltip('Aumentar quantidade'));
        await tester.pump();
        expect(_ctaLabel(tester), 'Adicionar 2 ao pedido · R\$ 21,00');

        await submitItem(tester);
        expect(find.text('Novo pedido · 2 itens'), findsOneWidget);
        expect(find.text('R\$ 21,00'), findsOneWidget);

        await openReview(tester);
        expect(find.text('sem Tomate · + Queijo extra'), findsOneWidget);
      },
    );

    testWidgets('requires the sauce after turning the option on', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await openProduct(tester, '1001', 'Hambúrguer Clássico');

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

    testWidgets('a product with sizes requires the choice and uses its price', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await openProduct(tester, '2001', 'Refrigerante');

      expect(_ctaLabel(tester), 'Falta: Tamanho');

      await tester.tap(find.text('Grande'));
      await tester.pump();

      expect(_ctaLabel(tester), 'Adicionar 1 ao pedido · R\$ 3,20');
    });

    testWidgets('a combo shows the included choice and a sold-out option', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await openProduct(tester, '3001', 'Combo Hambúrguer');

      expect(find.text('incluso'), findsWidgets);
      expect(find.text('Esgotado'), findsOneWidget);
      expect(_ctaLabel(tester), 'Falta: Escolha o hambúrguer');
    });

    testWidgets('the note appears in the review', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await openProduct(tester, '1001', 'Hambúrguer Clássico');

      await tester.enterText(
        find.byKey(const Key('item-notes')),
        'Bem passado',
      );
      await tester.pump();
      await submitItem(tester);
      await openReview(tester);

      expect(find.text('“Bem passado”'), findsOneWidget);
    });

    testWidgets('clears the search after adding', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);

      await addClassic(tester);

      final field = tester.widget<TextField>(
        find.byKey(const Key('catalog-search')),
      );
      expect(field.controller!.text, isEmpty);
    });
  });

  group('review', () {
    testWidgets('changes the quantity and updates the total', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await addClassic(tester);
      await openReview(tester);

      await tester.tap(find.byTooltip('Mais Hambúrguer Clássico'));
      await tester.pump();

      expect(find.text('R\$ 19,00'), findsNWidgets(2));
    });

    testWidgets('edits the item keeping the choices', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await openProduct(tester, '1001', 'Hambúrguer Clássico');
      await tester.tap(find.text('Tomate'));
      await tester.pump();
      await submitItem(tester);
      await openReview(tester);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(find.text('sem tomate'), findsOneWidget);
      expect(_ctaLabel(tester), 'Salvar alterações · R\$ 9,50');

      await tester.tap(find.text('Alface'));

      await tester.pump();
      await submitItem(tester);

      expect(find.text('Mesa 12 · Novo pedido'), findsOneWidget);
      expect(find.text('sem Alface · sem Tomate'), findsOneWidget);
      expect(find.text('Editar'), findsOneWidget);
    });

    testWidgets('removes and undoes the removal', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await addClassic(tester);
      await openReview(tester);

      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(find.text('Nenhum item no pedido'), findsOneWidget);

      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();

      expect(find.text('Hambúrguer Clássico'), findsOneWidget);
    });

    testWidgets('adding more items goes back to the menu', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await addClassic(tester);
      await openReview(tester);

      await tester.tap(find.text('Adicionar mais itens'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('catalog-search')), findsOneWidget);
      expect(find.text('Novo pedido · 1 item'), findsOneWidget);
    });
  });

  group('submission', () {
    testWidgets(
      'confirms with table, number and summary, and clears the order',
      (tester) async {
        await pumpSignedIn(tester);
        await _openTableCatalog(tester);
        await addClassic(tester);
        await openReview(tester);

        await tester.tap(find.text('Enviar para a cozinha'));
        await tester.pumpAndSettle();

        expect(find.text('Pedido enviado para a cozinha!'), findsOneWidget);
        expect(find.text('Mesa 12 · 1 item · R\$ 9,50'), findsOneWidget);
        expect(find.text('4521'), findsOneWidget);

        await tester.tap(find.text('Nova mesa'));
        await tester.pumpAndSettle();
        expect(find.text('Qual é a mesa?'), findsOneWidget);

        await openTable(tester, '12');
        expect(find.text('Adicionar itens'), findsOneWidget);
      },
    );

    testWidgets('on failure, keeps the order and allows resending', (
      tester,
    ) async {
      final orders = _FlakyOrderRepository();
      await pumpSignedIn(tester, orders: orders);
      await _openTableCatalog(tester);
      await addClassic(tester);
      await openReview(tester);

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

  group('draft', () {
    testWidgets('stays separate per table and continues when coming back', (
      tester,
    ) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await addClassic(tester);

      await tester.tap(find.byTooltip('Voltar para a mesa'));
      await tester.pumpAndSettle();
      expect(find.text('Continuar pedido · 1 item'), findsOneWidget);

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();
      await openTable(tester, '7');
      expect(find.text('Adicionar itens'), findsOneWidget);

      await tester.tap(find.byTooltip('Trocar de mesa'));
      await tester.pumpAndSettle();
      await openTable(tester, '12');
      expect(find.text('Continuar pedido · 1 item'), findsOneWidget);
    });

    testWidgets('is discarded when signing out', (tester) async {
      await pumpSignedIn(tester);
      await _openTableCatalog(tester);
      await addClassic(tester);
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
      await openTable(tester, '12');

      expect(find.text('Adicionar itens'), findsOneWidget);
    });
  });

  group('routes without navigation data', () {
    void goTo(WidgetTester tester, String location) =>
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go(location);

    testWidgets("product without an item goes back to the table's menu", (
      tester,
    ) async {
      await pumpSignedIn(tester);

      goTo(tester, '/mesa/12/itens/produto');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Mesa 12 · Adicionar itens'), findsOneWidget);
    });

    testWidgets('confirmation without an order goes back to the table', (
      tester,
    ) async {
      await pumpSignedIn(tester);

      goTo(tester, '/mesa/12/enviado');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Pedido enviado para a cozinha!'), findsNothing);
      expect(find.text('Mesa 12'), findsOneWidget);
    });
  });

  group('small screens', () {
    testWidgets('the full flow fits in 320 x 568', (tester) async {
      await pumpSignedIn(tester, size: const Size(320, 568));
      await _openTableCatalog(tester);
      expect(tester.takeException(), isNull);

      await openProduct(tester, '1001', 'Hambúrguer Clássico');
      expect(tester.takeException(), isNull);

      await submitItem(tester);
      await openReview(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Enviar para a cozinha'), findsOneWidget);
    });
  });
}
