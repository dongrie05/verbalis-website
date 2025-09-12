import 'package:verbalis/core/models/puzzle_state.dart';

String useHint(PuzzleState state) {
  if (state.puzzle.hints.isEmpty) return '';
  return state.puzzle.hints.first;
}


