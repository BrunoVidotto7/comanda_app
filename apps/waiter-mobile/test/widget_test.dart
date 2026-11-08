import 'package:flutter_test/flutter_test.dart';

import 'package:waiter_mobile/main.dart';

void main() {
  testWidgets('abre a tela inicial do app', (WidgetTester tester) async {
    await tester.pumpWidget(const ComandaApp());

    expect(find.text('Comanda'), findsOneWidget);
  });
}
