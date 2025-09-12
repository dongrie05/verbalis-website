// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'puzzle.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PuzzleAdapter extends TypeAdapter<Puzzle> {
  @override
  final int typeId = 0;

  @override
  Puzzle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Puzzle(
      id: fields[0] as String,
      lang: fields[1] as String,
      difficulty: fields[2] as String,
      seed: fields[3] as int,
      words: (fields[4] as List).cast<String>(),
      groups: (fields[5] as List).cast<Group>(),
      hints: (fields[6] as List).cast<String>(),
      createdAt: fields[7] as String,
      version: fields[8] as int,
    );
  }

  @override
  void write(BinaryWriter writer, Puzzle obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.lang)
      ..writeByte(2)
      ..write(obj.difficulty)
      ..writeByte(3)
      ..write(obj.seed)
      ..writeByte(4)
      ..write(obj.words)
      ..writeByte(5)
      ..write(obj.groups)
      ..writeByte(6)
      ..write(obj.hints)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.version);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PuzzleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PuzzleProgressAdapter extends TypeAdapter<PuzzleProgress> {
  @override
  final int typeId = 2;

  @override
  PuzzleProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PuzzleProgress(
      puzzleId: fields[0] as String,
      groupsResolved: (fields[1] as List).cast<int>(),
      errors: fields[2] as int,
      hintUsed: fields[3] as bool,
      startTime: fields[4] as DateTime,
      selectedWords: (fields[5] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, PuzzleProgress obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.puzzleId)
      ..writeByte(1)
      ..write(obj.groupsResolved)
      ..writeByte(2)
      ..write(obj.errors)
      ..writeByte(3)
      ..write(obj.hintUsed)
      ..writeByte(4)
      ..write(obj.startTime)
      ..writeByte(5)
      ..write(obj.selectedWords);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PuzzleProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
