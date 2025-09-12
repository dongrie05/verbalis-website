import 'package:hive/hive.dart';

part 'history_entry.g.dart';

@HiveType(typeId: 3)
class HistoryEntry {
  @HiveField(0)
  final String puzzleId;

  @HiveField(1)
  final DateTime finishedAt;

  @HiveField(2)
  final int durationSec;

  @HiveField(3)
  final int errors;

  @HiveField(4)
  final bool completed;

  const HistoryEntry({
    required this.puzzleId,
    required this.finishedAt,
    required this.durationSec,
    required this.errors,
    required this.completed,
  });
}


