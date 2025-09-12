import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbalis/widgets/word_tile.dart';

void main() {
  testWidgets('initial grid golden-ish', (tester) async {
    final words = List.generate(16, (i) => 'W$i');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final w in words)
              WordTile(word: w, selected: false, onTap: () {}),
          ],
        ),
      ),
    ));
    expect(find.text('W0'), findsOneWidget);
  });

  testWidgets('3 selected', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Wrap(children: [
          WordTile(word: 'a', selected: true, onTap: _noop),
          WordTile(word: 'b', selected: true, onTap: _noop),
          WordTile(word: 'c', selected: true, onTap: _noop),
          WordTile(word: 'd', selected: false, onTap: _noop),
        ]),
      ),
    ));
    expect(find.byType(WordTile), findsNWidgets(4));
  });
}

void _noop() {}


