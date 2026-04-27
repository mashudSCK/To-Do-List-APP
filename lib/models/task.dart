// lib/models/task.dart

import 'package:hive/hive.dart';
import '../core/constants.dart';

part 'task_adapter.dart';

class Task extends HiveObject {
  String id;
  String title;
  String description;
  String category; // stores TaskCategory.name
  DateTime? dueDate;
  bool isCompleted;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.category = 'personal',
    this.dueDate,
    this.isCompleted = false,
    required this.createdAt,
  });

  TaskCategory get taskCategory => taskCategoryFromString(category);

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? dueDate,
    bool? isCompleted,
    DateTime? createdAt,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Task(id: $id, title: $title)';
}
