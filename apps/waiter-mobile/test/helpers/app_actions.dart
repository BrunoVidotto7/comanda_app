import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Passos de uso do app repetidos pelos testes de fluxo.

Future<void> fillLogin(
  WidgetTester tester, {
  String username = 'garcom',
  String password = '1234',
}) async {
  await tester.enterText(find.byKey(const Key('login-username')), username);
  await tester.enterText(find.byKey(const Key('login-password')), password);
}

Future<void> signIn(
  WidgetTester tester, {
  String username = 'garcom',
  String password = '1234',
}) async {
  await fillLogin(tester, username: username, password: password);
  await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
  await tester.pumpAndSettle();
}

Finder navItem(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(navItem(label));
  await tester.pumpAndSettle();
}

Future<void> typeTable(WidgetTester tester, String number) async {
  for (final digit in number.split('')) {
    await tester.tap(find.widgetWithText(InkWell, digit));
    await tester.pump();
  }
}

/// Digita o número no teclado e abre a mesa.
Future<void> openTable(WidgetTester tester, String number) async {
  await typeTable(tester, number);
  await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa $number'));
  await tester.pumpAndSettle();
}

/// Da tela da mesa, abre o cardápio para lançar itens.
Future<void> openCatalog(WidgetTester tester) async {
  await tester.tap(find.text('Adicionar itens'));
  await tester.pumpAndSettle();
}

Future<void> searchCatalog(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const Key('catalog-search')), query);
  await tester.pumpAndSettle();
}

/// No cardápio, busca pelo código e abre a personalização do produto.
Future<void> openProduct(WidgetTester tester, String code, String name) async {
  await searchCatalog(tester, code);
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

/// Na personalização, adiciona o item ao pedido.
Future<void> submitItem(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('item-submit')));
  await tester.pumpAndSettle();
}

/// No cardápio, adiciona um Hambúrguer Clássico sem alterações.
Future<void> addClassic(WidgetTester tester) async {
  await openProduct(tester, '1001', 'Hambúrguer Clássico');
  await submitItem(tester);
}

Future<void> openReview(WidgetTester tester) async {
  await tester.tap(find.text('Ver resumo'));
  await tester.pumpAndSettle();
}

/// No cardápio, revisa e envia o pedido em montagem.
Future<void> sendDraft(WidgetTester tester) async {
  await openReview(tester);
  await tester.tap(find.text('Enviar para a cozinha'));
  await tester.pumpAndSettle();
}
