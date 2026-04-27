// lib/services/task_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../core/constants.dart';

class TaskService {
  Box<Task> get _box => Hive.box<Task>(AppConstants.hiveTaskBox);

  List<Task> getAllTasks() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task);
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  Future<void> toggleComplete(Task task) async {
    final updated = task.copyWith(isCompleted: !task.isCompleted);
    await _box.put(updated.id, updated);
  }
}
