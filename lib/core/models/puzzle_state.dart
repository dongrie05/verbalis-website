import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/puzzle.dart';

class PuzzleState {
  final Puzzle puzzle;
  final List<String> selected;
  final List<Group> groups;
  final List<int> resolvedGroupIndexes;
  final bool hintUsed;
  final int errors;

  const PuzzleState({
    required this.puzzle,
    required this.selected,
    required this.groups,
    required this.resolvedGroupIndexes,
    required this.hintUsed,
    required this.errors,
  });

  List<Group> get resolvedGroups {
    return resolvedGroupIndexes.map((index) => groups[index]).toList();
  }

  PuzzleState copyWith({
    List<String>? selected,
    List<Group>? groups,
    List<int>? resolvedGroupIndexes,
    bool? hintUsed,
    int? errors,
  }) {
    return PuzzleState(
      puzzle: puzzle,
      selected: selected ?? this.selected,
      groups: groups ?? this.groups,
      resolvedGroupIndexes:
          resolvedGroupIndexes ?? this.resolvedGroupIndexes,
      hintUsed: hintUsed ?? this.hintUsed,
      errors: errors ?? this.errors,
    );
  }
}


