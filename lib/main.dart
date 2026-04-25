import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/task.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Hive
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }
    final taskBox = await Hive.openBox<Task>(TaskProvider.boxName);

    // Persisted theme
    final themeProvider = await ThemeProvider.load();

    // Has the user finished onboarding?
    final prefs = await SharedPreferences.getInstance();
    final onboarded = prefs.getBool(OnboardingScreen.prefKey) ?? false;

    runApp(SmartTodoApp(
      taskBox: taskBox,
      themeProvider: themeProvider,
      onboarded: onboarded,
    ));
  } catch (e, stack) {
    runApp(_ErrorApp(error: e.toString(), stack: stack.toString()));
  }
}

/// Shown only if initialization crashes — makes the error visible
/// instead of leaving a blank white screen.
class _ErrorApp extends StatelessWidget {
  final String error;
  final String stack;
  const _ErrorApp({required this.error, required this.stack});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFFFEF2F2),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 48),
              const SizedBox(height: 16),
              const Text(
                'App failed to start',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF991B1B),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                error,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF7F1D1D),
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                stack,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF9CA3AF),
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SmartTodoApp extends StatelessWidget {
  final Box<Task> taskBox;
  final ThemeProvider themeProvider;
  final bool onboarded;

  const SmartTodoApp({
    super.key,
    required this.taskBox,
    required this.themeProvider,
    required this.onboarded,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(box: taskBox),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Smart To-Do',
            debugShowCheckedModeBanner: false,
            themeMode: theme.mode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: onboarded ? const HomeScreen() : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
