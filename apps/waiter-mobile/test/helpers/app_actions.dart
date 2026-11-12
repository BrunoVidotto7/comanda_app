import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// App usage steps repeated by the flow tests.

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

/// Types the number on the keypad and opens the table.
Future<void> openTable(WidgetTester tester, String number) async {
  await typeTable(tester, number);
  await tester.tap(find.widgetWithText(FilledButton, 'Abrir mesa $number'));
  await tester.pumpAndSettle();
}

/// From the table screen, opens the menu to place items.
Future<void> openCatalog(WidgetTester tester) async {
  await tester.tap(find.text('Adicionar itens'));
  await tester.pumpAndSettle();
}

Future<void> searchCatalog(WidgetTester tester, String query) async {
  await tester.enterText(find.byKey(const Key('catalog-search')), query);
  await tester.pumpAndSettle();
}

/// On the menu, searches by code and opens the product customization.
Future<void> openProduct(WidgetTester tester, String code, String name) async {
  await searchCatalog(tester, code);
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

/// On the customization screen, adds the item to the order.
Future<void> submitItem(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('item-submit')));
  await tester.pumpAndSettle();
}

/// On the menu, adds a Hambúrguer Clássico without changes.
Future<void> addClassic(WidgetTester tester) async {
  await openProduct(tester, '1001', 'Hambúrguer Clássico');
  await submitItem(tester);
}

Future<void> openReview(WidgetTester tester) async {
  await tester.tap(find.text('Ver resumo'));
  await tester.pumpAndSettle();
}

/// On the menu, reviews and submits the order draft.
Future<void> sendDraft(WidgetTester tester) async {
  await openReview(tester);
  await tester.tap(find.text('Enviar para a cozinha'));
  await tester.pumpAndSettle();
}
