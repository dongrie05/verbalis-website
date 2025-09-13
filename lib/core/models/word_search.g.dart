// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'word_search.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WordSearchAdapter extends TypeAdapter<WordSearch> {
  @override
  final int typeId = 10;

  @override
  WordSearch read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WordSearch(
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
  void write(BinaryWriter writer, WordSearch obj) {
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
      other is WordSearchAdapter &&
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
      puzzle: fields[0] as WordSearch,
      foundWordIndexes: (fields[1] as List).cast<int>(),
      selections: (fields[2] as List).cast<WordSearchSelection>(),
      isCompleted: fields[3] as bool,
      showLevelCompletion: fields[4] as bool,
      hintsUsed: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, WordSearchState obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.puzzle)
      ..writeByte(1)
      ..write(obj.foundWordIndexes)
      ..writeByte(2)
      ..write(obj.selections)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.showLevelCompletion)
      ..writeByte(5)
      ..write(obj.hintsUsed);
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

class WordSearchSelectionAdapter extends TypeAdapter<WordSearchSelection> {
  @override
  final int typeId = 14;

  @override
  WordSearchSelection read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WordSearchSelection(
      startRow: fields[0] as int,
      startCol: fields[1] as int,
      endRow: fields[2] as int,
      endCol: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, WordSearchSelection obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.startRow)
      ..writeByte(1)
      ..write(obj.startCol)
      ..writeByte(2)
      ..write(obj.endRow)
      ..writeByte(3)
      ..write(obj.endCol);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WordSearchSelectionAdapter &&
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
