// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_search_puzzle.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WordSearchPuzzleAdapter extends TypeAdapter<WordSearchPuzzle> {
  @override
  final int typeId = 10;

  @override
  WordSearchPuzzle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WordSearchPuzzle(
      id: fields[0] as String,
      level: fields[1] as int,
      gridSize: fields[2] as int,
      grid: (fields[3] as List)
          .map((dynamic e) => (e as List).cast<String>())
          .toList(),
      words: (fields[4] as List).cast<WordSearchWord>(),
      category: fields[5] as String,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, WordSearchPuzzle obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.level)
      ..writeByte(2)
      ..write(obj.gridSize)
      ..writeByte(3)
      ..write(obj.grid)
      ..writeByte(4)
      ..write(obj.words)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordSearchPuzzleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WordSearchWordAdapter extends TypeAdapter<WordSearchWord> {
  @override
  final int typeId = 11;

  @override
  WordSearchWord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WordSearchWord(
      word: fields[0] as String,
      startRow: fields[1] as int,
      startCol: fields[2] as int,
      endRow: fields[3] as int,
      endCol: fields[4] as int,
      direction: fields[5] as WordSearchDirection,
      isFound: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WordSearchWord obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.word)
      ..writeByte(1)
      ..write(obj.startRow)
      ..writeByte(2)
      ..write(obj.startCol)
      ..writeByte(3)
      ..write(obj.endRow)
      ..writeByte(4)
      ..write(obj.endCol)
      ..writeByte(5)
      ..write(obj.direction)
      ..writeByte(6)
      ..write(obj.isFound);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordSearchWordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WordSearchStateAdapter extends TypeAdapter<WordSearchState> {
  @override
  final int typeId = 13;

  @override
  WordSearchState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WordSearchState(
      puzzle: fields[0] as WordSearchPuzzle,
      foundWords: (fields[1] as List).cast<WordSearchWord>(),
      selectedCells: (fields[2] as List)
          .map((dynamic e) => (e as List).cast<bool>())
          .toList(),
      startRow: fields[3] as int,
      startCol: fields[4] as int,
      isSelecting: fields[5] as bool,
      errors: fields[6] as int,
      isCompleted: fields[7] as bool,
      showLevelCompletion: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, WordSearchState obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.puzzle)
      ..writeByte(1)
      ..write(obj.foundWords)
      ..writeByte(2)
      ..write(obj.selectedCells)
      ..writeByte(3)
      ..write(obj.startRow)
      ..writeByte(4)
      ..write(obj.startCol)
      ..writeByte(5)
      ..write(obj.isSelecting)
      ..writeByte(6)
      ..write(obj.errors)
      ..writeByte(7)
      ..write(obj.isCompleted)
      ..writeByte(8)
      ..write(obj.showLevelCompletion);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordSearchStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class WordSearchDirectionAdapter extends TypeAdapter<WordSearchDirection> {
  @override
  final int typeId = 12;

  @override
  WordSearchDirection read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return WordSearchDirection.horizontal;
      case 1:
        return WordSearchDirection.vertical;
      case 2:
        return WordSearchDirection.diagonalUp;
      case 3:
        return WordSearchDirection.diagonalDown;
      default:
        return WordSearchDirection.horizontal;
    }
  }

  @override
  void write(BinaryWriter writer, WordSearchDirection obj) {
    switch (obj) {
      case WordSearchDirection.horizontal:
        writer.writeByte(0);
        break;
      case WordSearchDirection.vertical:
        writer.writeByte(1);
        break;
      case WordSearchDirection.diagonalUp:
        writer.writeByte(2);
        break;
      case WordSearchDirection.diagonalDown:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordSearchDirectionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
