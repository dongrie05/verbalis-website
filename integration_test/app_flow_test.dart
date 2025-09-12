import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:verbalis/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('load daily -> select -> submit', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // navigate to daily
    expect(find.text('Jogo diário'), findsOneWidget);
    await tester.tap(find.text('Jogo diário'));
    await tester.pumpAndSettle();

    // select four chips if present
    final chips = find.byType(FilterChip);
    for (var i = 0; i < 4 && i < tester.widgetList(chips).length; i++) {
      await tester.tap(chips.at(i));
    }
    await tester.pump();

    // submit
    await tester.tap(find.text('Submeter'));
    await tester.pump();
  });
}


