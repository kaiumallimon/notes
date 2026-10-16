import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/strings/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/dynamic_color_service.dart';
import 'core/theme/motion_physics.dart';
import 'features/folders/presentation/providers/folders_provider.dart';
import 'features/notes/presentation/providers/notes_provider.dart';
import 'features/settings/presentation/providers/settings_provider.dart';
import 'features/tasks/presentation/providers/tasks_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive, SharedPreferences, repositories and dependency injection
  await ServiceLocator.init();

  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(
          value: sl<SettingsProvider>(),
        ),
        ChangeNotifierProvider<FoldersProvider>.value(
          value: sl<FoldersProvider>(),
        ),
        ChangeNotifierProvider<NotesProvider>(
          create: (_) => sl<NotesProvider>(),
        ),
        ChangeNotifierProvider<TasksProvider>(
          create: (_) => sl<TasksProvider>(),
        ),
        ChangeNotifierProvider<DynamicColorService>.value(
          value: sl<DynamicColorService>(),
        ),
      ],
      child: Consumer2<SettingsProvider, DynamicColorService>(
        builder: (context, settings, dynamicColors, _) {
          return MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            scrollBehavior: const AppScrollBehavior(),
            themeMode: settings.themeMode,
            theme: AppTheme.light(
              dynamicScheme: dynamicColors.lightDynamic,
              enableDynamic: settings.useDynamicColor,
              primaryColor: settings.primaryColor,
            ),
            darkTheme: AppTheme.dark(
              dynamicScheme: dynamicColors.darkDynamic,
              enableDynamic: settings.useDynamicColor,
              primaryColor: settings.primaryColor,
            ),
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
