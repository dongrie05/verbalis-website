import 'package:hive/hive.dart';

part 'word_search_puzzle.g.dart';

@HiveType(typeId: 10)
class WordSearchPuzzle {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int level;

  @HiveField(2)
  final int gridSize;

  @HiveField(3)
  final List<List<String>> grid;

  @HiveField(4)
  final List<WordSearchWord> words;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final DateTime createdAt;

  const WordSearchPuzzle({
    required this.id,
    required this.level,
    required this.gridSize,
    required this.grid,
    required this.words,
    required this.category,
    required this.createdAt,
  });

  factory WordSearchPuzzle.fromJson(Map<String, dynamic> json) {
    return WordSearchPuzzle(
      id: json['id'] as String,
      level: json['level'] as int,
      gridSize: json['gridSize'] as int,
      grid: (json['grid'] as List)
          .map((row) => (row as List).cast<String>())
          .toList(),
      words: (json['words'] as List)
          .map((word) => WordSearchWord.fromJson(word as Map<String, dynamic>))
          .toList(),
      category: json['category'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'level': level,
      'gridSize': gridSize,
      'grid': grid,
      'words': words.map((word) => word.toJson()).toList(),
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

@HiveType(typeId: 11)
class WordSearchWord {
  @HiveField(0)
  final String word;

  @HiveField(1)
  final int startRow;

  @HiveField(2)
  final int startCol;

  @HiveField(3)
  final int endRow;

  @HiveField(4)
  final int endCol;

  @HiveField(5)
  final WordSearchDirection direction;

  @HiveField(6)
  final bool isFound;

  const WordSearchWord({
    required this.word,
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
    required this.direction,
    this.isFound = false,
  });

  factory WordSearchWord.fromJson(Map<String, dynamic> json) {
    return WordSearchWord(
      word: json['word'] as String,
      startRow: json['startRow'] as int,
      startCol: json['startCol'] as int,
      endRow: json['endRow'] as int,
      endCol: json['endCol'] as int,
      direction: WordSearchDirection.values[json['direction'] as int],
      isFound: json['isFound'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'word': word,
      'startRow': startRow,
      'startCol': startCol,
      'endRow': endRow,
      'endCol': endCol,
      'direction': direction.index,
      'isFound': isFound,
    };
  }

  WordSearchWord copyWith({
    String? word,
    int? startRow,
    int? startCol,
    int? endRow,
    int? endCol,
    WordSearchDirection? direction,
    bool? isFound,
  }) {
    return WordSearchWord(
      word: word ?? this.word,
      startRow: startRow ?? this.startRow,
      startCol: startCol ?? this.startCol,
      endRow: endRow ?? this.endRow,
      endCol: endCol ?? this.endCol,
      direction: direction ?? this.direction,
      isFound: isFound ?? this.isFound,
    );
  }
}

@HiveType(typeId: 12)
enum WordSearchDirection {
  @HiveField(0)
  horizontal,
  @HiveField(1)
  vertical,
  @HiveField(2)
  diagonalUp,
  @HiveField(3)
  diagonalDown,
}

@HiveType(typeId: 13)
class WordSearchState {
  @HiveField(0)
  final WordSearchPuzzle puzzle;

  @HiveField(1)
  final List<WordSearchWord> foundWords;

  @HiveField(2)
  final List<List<bool>> selectedCells;

  @HiveField(3)
  final int startRow;

  @HiveField(4)
  final int startCol;

  @HiveField(5)
  final bool isSelecting;

  @HiveField(6)
  final int errors;

  @HiveField(7)
  final bool isCompleted;

  @HiveField(8)
  final bool showLevelCompletion;

  const WordSearchState({
    required this.puzzle,
    required this.foundWords,
    required this.selectedCells,
    required this.startRow,
    required this.startCol,
    required this.isSelecting,
    required this.errors,
    required this.isCompleted,
    this.showLevelCompletion = false,
  });

  WordSearchState copyWith({
    WordSearchPuzzle? puzzle,
    List<WordSearchWord>? foundWords,
    List<List<bool>>? selectedCells,
    int? startRow,
    int? startCol,
    bool? isSelecting,
    int? errors,
    bool? isCompleted,
    bool? showLevelCompletion,
  }) {
    return WordSearchState(
      puzzle: puzzle ?? this.puzzle,
      foundWords: foundWords ?? this.foundWords,
      selectedCells: selectedCells ?? this.selectedCells,
      startRow: startRow ?? this.startRow,
      startCol: startCol ?? this.startCol,
      isSelecting: isSelecting ?? this.isSelecting,
      errors: errors ?? this.errors,
      isCompleted: isCompleted ?? this.isCompleted,
      showLevelCompletion: showLevelCompletion ?? this.showLevelCompletion,
    );
  }
}
