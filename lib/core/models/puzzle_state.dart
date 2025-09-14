import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/puzzle.dart';

class PuzzleState {
  final Puzzle puzzle;
  final List<String> selected;
  final List<Group> groups;
  final List<int> resolvedGroupIndexes;
  final bool hintUsed;
  final int errors;
  final List<List<String>> dragZones;
  final List<String> wordGrid; // Grid of words that can be reordered
  final bool showLevelCompletion;
  final bool isCompleted;

  const PuzzleState({
    required this.puzzle,
    required this.selected,
    required this.groups,
    required this.resolvedGroupIndexes,
    required this.hintUsed,
    required this.errors,
    this.dragZones = const [[], [], [], []],
    required this.wordGrid,
    this.showLevelCompletion = false,
    this.isCompleted = false,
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
    List<List<String>>? dragZones,
    List<String>? wordGrid,
    bool? showLevelCompletion,
    bool? isCompleted,
  }) {
    return PuzzleState(
      puzzle: puzzle,
      selected: selected ?? this.selected,
      groups: groups ?? this.groups,
      resolvedGroupIndexes:
          resolvedGroupIndexes ?? this.resolvedGroupIndexes,
      hintUsed: hintUsed ?? this.hintUsed,
      errors: errors ?? this.errors,
      dragZones: dragZones ?? this.dragZones,
      wordGrid: wordGrid ?? this.wordGrid,
      showLevelCompletion: showLevelCompletion ?? this.showLevelCompletion,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}


