import 'package:flutter_test/flutter_test.dart';
import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/puzzle.dart';
import 'package:verbalis/core/models/puzzle_state.dart';
import 'package:verbalis/core/usecases/check_guess.dart';

void main() {
  PuzzleState makeState() {
    final puzzle = Puzzle(
      id: 'id',
      lang: 'pt-PT',
      difficulty: 'médio',
      seed: 1,
      words: const ['cão', 'gato', 'lobo', 'raposa', 'x', 'y', 'z', 'w', 'a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'],
      groups: const [
        Group(label: 'Animais', items: ['cão', 'gato', 'lobo', 'raposa'], color: '#000'),
        Group(label: 'Other', items: ['x', 'y', 'z', 'w'], color: '#111'),
        Group(label: 'Other2', items: ['a', 'b', 'c', 'd'], color: '#222'),
        Group(label: 'Other3', items: ['e', 'f', 'g', 'h'], color: '#333'),
      ],
      hints: const ['hint'],
      createdAt: 'now',
      version: 1,
    );
    return PuzzleState(
      puzzle: puzzle,
      selected: const [],
      groups: puzzle.groups,
      resolvedGroupIndexes: const [],
      hintUsed: false,
      errors: 0,
      wordGrid: puzzle.words,
    );
  }

  test('correct guess', () {
    final state = makeState();
    final res = checkGuess(['cão', 'gato', 'lobo', 'raposa'], state);
    expect(res.status, CheckStatus.correct);
    expect(res.correctGroupIndex, 0);
  });

  test('near miss (3/4)', () {
    final state = makeState();
    final res = checkGuess(['cão', 'gato', 'lobo', 'x'], state);
    expect(res.status, CheckStatus.nearMiss);
    expect(res.nearMissMatches, 3);
  });

  test('wrong (<=2 match)', () {
    final state = makeState();
    final res = checkGuess(['cão', 'gato', 'x', 'y'], state);
    expect(res.status, CheckStatus.wrong);
  });
}


