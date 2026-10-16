import 'package:hive/hive.dart';
import '../../domain/entities/folder_entity.dart';

/// Data model for Hive storage without code generators.
class FolderModel {
  final String id;
  final String name;
  final int colorIndex;
  final int createdAtMillis;

  const FolderModel({
    required this.id,
    required this.name,
    this.colorIndex = 0,
    required this.createdAtMillis,
  });

  /// Map to domain entity
  FolderEntity toEntity() {
    return FolderEntity(
      id: id,
      name: name,
      colorIndex: colorIndex,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
    );
  }

  /// Factory from domain entity
  factory FolderModel.fromEntity(FolderEntity entity) {
    return FolderModel(
      id: entity.id,
      name: entity.name,
      colorIndex: entity.colorIndex,
      createdAtMillis: entity.createdAt.millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorIndex': colorIndex,
      'createdAtMillis': createdAtMillis,
    };
  }

  factory FolderModel.fromMap(Map<dynamic, dynamic> map) {
    return FolderModel(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      colorIndex: map['colorIndex'] as int? ?? 0,
      createdAtMillis: map['createdAtMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
  }
}

/// Manual Hive TypeAdapter implementation for FolderModel (typeId: 2).
class FolderModelAdapter extends TypeAdapter<FolderModel> {
  @override
  final int typeId = 2;

  @override
  FolderModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FolderModel(
      id: fields[0] as String? ?? '',
      name: fields[1] as String? ?? '',
      colorIndex: fields[2] as int? ?? 0,
      createdAtMillis: fields[3] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, FolderModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.colorIndex)
      ..writeByte(3)
      ..write(obj.createdAtMillis);
  }
}
