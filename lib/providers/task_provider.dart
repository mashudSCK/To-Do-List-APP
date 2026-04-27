// lib/providers/task_provider.dart

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../core/constants.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service = TaskService();
  final NotificationService _notifications = NotificationService();
  final _uuid = const Uuid();

  List<Task> _tasks = [];
  String _searchQuery = '';
  String? _selectedCategory; // null = all
  Task? _selectedTask;
  bool _isDarkMode = false;

  TaskProvider() {
    _loadSettings();
    _loadTasks();
    Future.microtask(
      () => _notifications.rescheduleAll(
        _tasks.where((t) => !t.isCompleted),
      ),
    );
  }

  // ── Getters ──────────────────────────────────────────────
  List<Task> get allTasks => _tasks;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  Task? get selectedTask => _selectedTask;
  bool get isDarkMode => _isDarkMode;

  List<Task> get activeTasks => _filteredTasks(completed: false);
  List<Task> get completedTasks => _filteredTasks(completed: true);

  List<Task> _filteredTasks({required bool completed}) {
    return _tasks.where((t) {
      final matchesCompleted = t.isCompleted == completed;
      final matchesCategory =
          _selectedCategory == null || t.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.description.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCompleted && matchesCategory && matchesSearch;
    }).toList();
  }

  // ── Data loading ─────────────────────────────────────────
  void _loadTasks() {
    _tasks = _service.getAllTasks();
    notifyListeners();
  }

  void _loadSettings() {
    final box = Hive.box(AppConstants.hiveSettingsBox);
    _isDarkMode =
        box.get(AppConstants.darkModeKey, defaultValue: false) as bool;
  }

  // ── Task CRUD ─────────────────────────────────────────────
  Future<void> addTask({
    required String title,
    String description = '',
    required String category,
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      category: category,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
    await _service.addTask(task);
    await _notifications.scheduleDueTomorrow(task);
    _loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _service.updateTask(task);
    if (_selectedTask?.id == task.id) {
      _selectedTask = task;
    }
    if (task.dueDate == null || task.isCompleted) {
      await _notifications.cancelForTaskId(task.id);
    } else {
      await _notifications.scheduleDueTomorrow(task);
    }
    _loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _service.deleteTask(id);
    if (_selectedTask?.id == id) {
      _selectedTask = null;
    }
    await _notifications.cancelForTaskId(id);
    _loadTasks();
  }

  Future<void> toggleComplete(Task task) async {
    final willComplete = !task.isCompleted;
    await _service.toggleComplete(task);
    if (willComplete) {
      await _notifications.cancelForTaskId(task.id);
    } else if (task.dueDate != null) {
      await _notifications.scheduleDueTomorrow(
        task.copyWith(isCompleted: false),
      );
    }
    _loadTasks();
  }

  // ── Filters & UI state ───────────────────────────────────
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedTask(Task? task) {
    _selectedTask = task;
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final box = Hive.box(AppConstants.hiveSettingsBox);
    await box.put(AppConstants.darkModeKey, _isDarkMode);
    notifyListeners();
  }
}
