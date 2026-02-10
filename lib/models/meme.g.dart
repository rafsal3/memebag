// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meme.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MemeAdapter extends TypeAdapter<Meme> {
  @override
  final int typeId = 0;

  @override
  Meme read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Meme(
      id: fields[0] as String,
      title: fields[1] as String,
      filePath: fields[2] as String,
      fileType: fields[3] as String,
      tags: (fields[4] as List).cast<String>(),
      dateAdded: fields[5] as DateTime,
      fileSize: fields[6] as int,
      isFavorite: fields[7] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Meme obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.fileType)
      ..writeByte(4)
      ..write(obj.tags)
      ..writeByte(5)
      ..write(obj.dateAdded)
      ..writeByte(6)
      ..write(obj.fileSize)
      ..writeByte(7)
      ..write(obj.isFavorite);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MemeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
