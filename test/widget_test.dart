// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:verbalis/main.dart' as app;
import 'package:verbalis/core/providers/puzzle_controller.dart';

void main() {
  testWidgets('Home renders', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        hiveInitProvider.overrideWith((ref) async => null),
      ],
      child: const app.MyApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Jogo diário'), findsOneWidget);
  });
}
