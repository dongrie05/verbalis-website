import 'package:hive/hive.dart';

part 'group.g.dart';

@HiveType(typeId: 1)
class Group {
  @HiveField(0)
  final String label;

  @HiveField(1)
  final List<String> items;

  @HiveField(2)
  final String color;

  @HiveField(3)
  final bool isResolved;

  const Group({
    required this.label,
    required this.items,
    required this.color,
    this.isResolved = false,
  });
}


