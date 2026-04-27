// lib/core/constants.dart

class AppConstants {
  AppConstants._();

  static const String appName = 'Do your Tasks pls';
  static const String hiveTaskBox = 'tasks_box';
  static const String hiveSettingsBox = 'settings_box';
  static const String darkModeKey = 'dark_mode';

  // Responsive breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 1024.0;
}

enum TaskCategory {
  school,
  personal,
  work,
}

extension TaskCategoryExt on TaskCategory {
  String get label {
    switch (this) {
      case TaskCategory.school:
        return 'School';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.work:
        return 'Work';
    }
  }

  String get emoji {
    switch (this) {
      case TaskCategory.school:
        return '🎓';
      case TaskCategory.personal:
        return '🏠';
      case TaskCategory.work:
        return '💼';
    }
  }
}

TaskCategory taskCategoryFromString(String value) {
  return TaskCategory.values.firstWhere(
    (e) => e.name == value,
    orElse: () => TaskCategory.personal,
  );
}
