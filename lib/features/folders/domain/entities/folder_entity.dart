import 'package:flutter/foundation.dart';

/// Pure domain entity representing a folder for categorizing notes.
@immutable
class FolderEntity {
  final String id;
  final String name;
  final int colorIndex;
  final DateTime createdAt;

  const FolderEntity({
    required this.id,
    required this.name,
    this.colorIndex = 0,
    required this.createdAt,
  });

  bool get isEmpty => name.trim().isEmpty;

  FolderEntity copyWith({
    String? id,
    String? name,
    int? colorIndex,
    DateTime? createdAt,
  }) {
    return FolderEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      colorIndex: colorIndex ?? this.colorIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FolderEntity &&
        other.id == id &&
        other.name == name &&
        other.colorIndex == colorIndex &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(id, name, colorIndex, createdAt);

  @override
  String toString() => 'FolderEntity(id: $id, name: $name, colorIndex: $colorIndex)';
}
