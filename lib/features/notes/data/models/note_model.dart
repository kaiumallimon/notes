import 'package:hive/hive.dart';
import '../../domain/entities/note_entity.dart';

/// Data model for Hive storage without code generators.
class NoteModel {
  final String id;
  final String title;
  final String content;
  final int createdAtMillis;
  final int updatedAtMillis;
  final bool isPinned;
  final bool isArchived;
  final int colorIndex;
  final List<String> tags;
  final String? folderId;
  final String alignment;

  const NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAtMillis,
    required this.updatedAtMillis,
    this.isPinned = false,
    this.isArchived = false,
    this.colorIndex = 0,
    this.tags = const [],
    this.folderId,
    this.alignment = 'left',
  });

  /// Map to domain entity
  NoteEntity toEntity() {
    return NoteEntity(
      id: id,
      title: title,
      content: content,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMillis),
      isPinned: isPinned,
      isArchived: isArchived,
      colorIndex: colorIndex,
      tags: tags,
      folderId: folderId,
      alignment: alignment,
    );
  }

  /// Factory from domain entity
  factory NoteModel.fromEntity(NoteEntity entity) {
    return NoteModel(
      id: entity.id,
      title: entity.title,
      content: entity.content,
      createdAtMillis: entity.createdAt.millisecondsSinceEpoch,
      updatedAtMillis: entity.updatedAt.millisecondsSinceEpoch,
      isPinned: entity.isPinned,
      isArchived: entity.isArchived,
      colorIndex: entity.colorIndex,
      tags: entity.tags,
      folderId: entity.folderId,
      alignment: entity.alignment,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAtMillis': createdAtMillis,
      'updatedAtMillis': updatedAtMillis,
      'isPinned': isPinned,
      'isArchived': isArchived,
      'colorIndex': colorIndex,
      'tags': tags,
      'folderId': folderId,
      'alignment': alignment,
    };
  }

  factory NoteModel.fromMap(Map<dynamic, dynamic> map) {
    return NoteModel(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      createdAtMillis: map['createdAtMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      updatedAtMillis: map['updatedAtMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      isPinned: map['isPinned'] as bool? ?? false,
      isArchived: map['isArchived'] as bool? ?? false,
      colorIndex: map['colorIndex'] as int? ?? 0,
      tags: (map['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      folderId: map['folderId'] as String?,
      alignment: map['alignment'] as String? ?? 'left',
    );
  }
}

/// Manual Hive TypeAdapter implementation (NO build_runner required).
class NoteModelAdapter extends TypeAdapter<NoteModel> {
  @override
  final int typeId = 0;

  @override
  NoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NoteModel(
      id: fields[0] as String? ?? '',
      title: fields[1] as String? ?? '',
      content: fields[2] as String? ?? '',
      createdAtMillis: fields[3] as int? ?? 0,
      updatedAtMillis: fields[4] as int? ?? 0,
      isPinned: fields[5] as bool? ?? false,
      isArchived: fields[6] as bool? ?? false,
      colorIndex: fields[7] as int? ?? 0,
      tags: (fields[8] as List?)?.cast<String>() ?? const [],
      folderId: fields[9] as String?,
      alignment: fields[10] as String? ?? 'left',
    );
  }

  @override
  void write(BinaryWriter writer, NoteModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.createdAtMillis)
      ..writeByte(4)
      ..write(obj.updatedAtMillis)
      ..writeByte(5)
      ..write(obj.isPinned)
      ..writeByte(6)
      ..write(obj.isArchived)
      ..writeByte(7)
      ..write(obj.colorIndex)
      ..writeByte(8)
      ..write(obj.tags)
      ..writeByte(9)
      ..write(obj.folderId)
      ..writeByte(10)
      ..write(obj.alignment);
  }
}
