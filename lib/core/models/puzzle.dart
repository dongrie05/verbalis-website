import 'package:hive/hive.dart';
import 'package:verbalis/core/models/group.dart';

part 'puzzle.g.dart';

@HiveType(typeId: 0)
class Puzzle {
  @HiveField(0)
  final String id; // e.g., 2025-09-10-ptPT-001

  @HiveField(1)
  final String lang; // pt-PT

  @HiveField(2)
  final String difficulty; // e.g., easy/medium/hard

  @HiveField(3)
  final int seed;

  @HiveField(4)
  final List<String> words; // 16 words

  @HiveField(5)
  final List<Group> groups; // 4 groups

  @HiveField(6)
  final List<String> hints; // 1 or more hints

  @HiveField(7)
  final String createdAt; // ISO string

  @HiveField(8)
  final int version; // schema/content version

  const Puzzle({
    required this.id,
    required this.lang,
    required this.difficulty,
    required this.seed,
    required this.words,
    required this.groups,
    required this.hints,
    required this.createdAt,
    required this.version,
  });
}

@HiveType(typeId: 2)
class PuzzleProgress {
  @HiveField(0)
  final String puzzleId;

  @HiveField(1)
  final List<int> groupsResolved; // indices of resolved groups

  @HiveField(2)
  final int errors;

  @HiveField(3)
  final bool hintUsed;

  @HiveField(4)
  final DateTime startTime;

  @HiveField(5)
  final List<String> selectedWords; // current selections

  const PuzzleProgress({
    required this.puzzleId,
    required this.groupsResolved,
    required this.errors,
    required this.hintUsed,
    required this.startTime,
    required this.selectedWords,
  });
}


