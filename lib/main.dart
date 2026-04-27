// lib/main.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'core/constants.dart';
import 'core/theme.dart';
import 'models/task.dart';
import 'providers/task_provider.dart';
import 'services/notification_service.dart';
import 'widgets/app_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters (guard against duplicate registration)
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TaskAdapter());
  }

  // Open boxes
  await Hive.openBox<Task>(AppConstants.hiveTaskBox);
  await Hive.openBox(AppConstants.hiveSettingsBox);

  // Initialize notifications
  await NotificationService().init();

  runApp(
    ChangeNotifierProvider(
      create: (_) => TaskProvider(),
      child: const StudentTaskManagerApp(),
    ),
  );
}

class StudentTaskManagerApp extends StatelessWidget {
  const StudentTaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.select<TaskProvider, bool>((p) => p.isDarkMode);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const AppShell(),
    );
  }
}
