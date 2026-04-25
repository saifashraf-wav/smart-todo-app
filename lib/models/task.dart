import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

/// Priority levels for a task.
enum TaskPriority { low, medium, high }

extension TaskPriorityX on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return const Color(0xFF22C55E); // green
      case TaskPriority.medium:
        return const Color(0xFFF59E0B); // amber
      case TaskPriority.high:
        return const Color(0xFFEF4444); // red
    }
  }
}

/// Default categories. Plain strings — easy to extend later.
class TaskCategory {
  static const String personal = 'Personal';
  static const String work = 'Work';
  static const String study = 'Study';
  static const String shopping = 'Shopping';
  static const String health = 'Health';
  static const String other = 'Other';

  static const List<String> all = [
    personal,
    work,
    study,
    shopping,
    health,
    other,
  ];

  static IconData iconFor(String category) {
    switch (category) {
      case personal:
        return Icons.person_rounded;
      case work:
        return Icons.work_rounded;
      case study:
        return Icons.school_rounded;
      case shopping:
        return Icons.shopping_bag_rounded;
      case health:
        return Icons.favorite_rounded;
      default:
        return Icons.label_rounded;
    }
  }

  static Color colorFor(String category) {
    switch (category) {
      case personal:
        return const Color(0xFF8B5CF6);
      case work:
        return const Color(0xFF3B82F6);
      case study:
        return const Color(0xFF10B981);
      case shopping:
        return const Color(0xFFF97316);
      case health:
        return const Color(0xFFEC4899);
      default:
        return const Color(0xFF64748B);
    }
  }
}

/// Task model — persisted in Hive box "tasks".
class Task extends HiveObject {
  String id;
  String title;
  String category;
  TaskPriority priority;
  bool isCompleted;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.category = TaskCategory.personal,
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

/// Hand-written Hive TypeAdapter for [Task]. typeId = 0.
/// We avoid build_runner so the project stays simple to defend.
class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      category: (fields[2] as String?) ?? TaskCategory.personal,
      priority: TaskPriority.values[(fields[3] as int?) ?? 1],
      isCompleted: (fields[4] as bool?) ?? false,
      createdAt: (fields[5] as DateTime?) ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.priority.index)
      ..writeByte(4)
      ..write(obj.isCompleted)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
