// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'puzzle_meta.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PuzzleMetaAdapter extends TypeAdapter<PuzzleMeta> {
  @override
  final int typeId = 4;

  @override
  PuzzleMeta read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PuzzleMeta(
      id: fields[0] as String,
      dateLocal: fields[1] as DateTime,
      lang: fields[2] as String,
      title: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PuzzleMeta obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.dateLocal)
      ..writeByte(2)
      ..write(obj.lang)
      ..writeByte(3)
      ..write(obj.title);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PuzzleMetaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
