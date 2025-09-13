import 'package:hive/hive.dart';

part 'word_search.g.dart';

@HiveType(typeId: 10)
class WordSearch {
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

  WordSearch({
    required this.id,
    required this.level,
    required this.gridSize,
    required this.grid,
    required this.words,
    required this.category,
    required this.createdAt,
  });

  WordSearch copyWith({
    String? id,
    int? level,
    int? gridSize,
    List<List<String>>? grid,
    List<WordSearchWord>? words,
    String? category,
    DateTime? createdAt,
  }) {
    return WordSearch(
      id: id ?? this.id,
      level: level ?? this.level,
      gridSize: gridSize ?? this.gridSize,
      grid: grid ?? this.grid,
      words: words ?? this.words,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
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

  WordSearchWord({
    required this.word,
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
    required this.direction,
    this.isFound = false,
  });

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
  final WordSearch puzzle;
  
  @HiveField(1)
  final List<int> foundWordIndexes;
  
  @HiveField(2)
  final List<WordSearchSelection> selections;
  
  @HiveField(3)
  final bool isCompleted;
  
  @HiveField(4)
  final bool showLevelCompletion;
  
  @HiveField(5)
  final int hintsUsed;

  WordSearchState({
    required this.puzzle,
    this.foundWordIndexes = const [],
    this.selections = const [],
    this.isCompleted = false,
    this.showLevelCompletion = false,
    this.hintsUsed = 0,
  });

  WordSearchState copyWith({
    WordSearch? puzzle,
    List<int>? foundWordIndexes,
    List<WordSearchSelection>? selections,
    bool? isCompleted,
    bool? showLevelCompletion,
    int? hintsUsed,
  }) {
    return WordSearchState(
      puzzle: puzzle ?? this.puzzle,
      foundWordIndexes: foundWordIndexes ?? this.foundWordIndexes,
      selections: selections ?? this.selections,
      isCompleted: isCompleted ?? this.isCompleted,
      showLevelCompletion: showLevelCompletion ?? this.showLevelCompletion,
      hintsUsed: hintsUsed ?? this.hintsUsed,
    );
  }
}

@HiveType(typeId: 14)
class WordSearchSelection {
  @HiveField(0)
  final int startRow;
  
  @HiveField(1)
  final int startCol;
  
  @HiveField(2)
  final int endRow;
  
  @HiveField(3)
  final int endCol;

  WordSearchSelection({
    required this.startRow,
    required this.startCol,
    required this.endRow,
    required this.endCol,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordSearchSelection &&
        other.startRow == startRow &&
        other.startCol == startCol &&
        other.endRow == endRow &&
        other.endCol == endCol;
  }

  @override
  int get hashCode {
    return startRow.hashCode ^
        startCol.hashCode ^
        endRow.hashCode ^
        endCol.hashCode;
  }
}
