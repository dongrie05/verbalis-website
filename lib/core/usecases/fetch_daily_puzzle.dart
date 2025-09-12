import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:verbalis/core/models/group.dart';
import 'package:verbalis/core/models/puzzle.dart';

Future<Puzzle> fetchDailyPuzzle(DateTime dateLocal) async {
  final y = dateLocal.year.toString().padLeft(4, '0');
  final m = dateLocal.month.toString().padLeft(2, '0');
  final d = dateLocal.day.toString().padLeft(2, '0');
  final id = '$y-$m-$d-ptPT-001';
  final path = 'assets/puzzles/pt-PT/$id.json';
  final jsonStr = await rootBundle.loadString(path);
  final map = json.decode(jsonStr) as Map<String, dynamic>;
  return _fromJson(map);
}

Puzzle _fromJson(Map<String, dynamic> json) {
  final groups = (json['groups'] as List)
      .map((g) => Group(
            label: g['label'] as String,
            items: (g['items'] as List).cast<String>(),
            color: (g['color'] as String?) ?? 'grey',
            isResolved: (g['isResolved'] as bool?) ?? false,
          ))
      .toList();
  return Puzzle(
    id: json['id'] as String,
    lang: json['lang'] as String,
    difficulty: json['difficulty'] as String,
    seed: json['seed'] as int,
    words: (json['words'] as List).cast<String>(),
    groups: groups,
    hints: (json['hints'] as List).cast<String>(),
    createdAt: json['createdAt'] as String,
    version: json['version'] as int,
  );
}


