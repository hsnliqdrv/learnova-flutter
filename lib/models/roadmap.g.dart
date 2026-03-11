// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roadmap.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoadmapAdapter extends TypeAdapter<Roadmap> {
  @override
  final int typeId = 0;

  @override
  Roadmap read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Roadmap(
      title: fields[0] as String,
      steps: (fields[1] as List?)?.cast<StepModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, Roadmap obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.steps);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoadmapAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
