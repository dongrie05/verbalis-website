import 'package:hive/hive.dart';

part 'puzzle_meta.g.dart';

@HiveType(typeId: 4)
class PuzzleMeta {
  @HiveField(0)
  final String id; // same as puzzle id

  @HiveField(1)
  final DateTime dateLocal; // local date for daily puzzle

  @HiveField(2)
  final String lang; // e.g., pt-PT

  @HiveField(3)
  final String title; // optional display title

  const PuzzleMeta({
    required this.id,
    required this.dateLocal,
    required this.lang,
    required this.title,
  });
}


