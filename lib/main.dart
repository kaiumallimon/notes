import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';
import 'core/strings/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/notes/presentation/providers/notes_provider.dart';
import 'features/settings/presentation/providers/settings_provider.dart';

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
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => sl<SettingsProvider>(),
        ),
        ChangeNotifierProvider<NotesProvider>(
          create: (_) => sl<NotesProvider>(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return DynamicColorBuilder(
            builder: (lightDynamic, darkDynamic) {
              return MaterialApp.router(
                title: AppStrings.appName,
                debugShowCheckedModeBanner: false,
                themeMode: settings.themeMode,
                theme: AppTheme.light(
                  dynamicScheme: lightDynamic,
                  enableDynamic: settings.useDynamicColor,
                ),
                darkTheme: AppTheme.dark(
                  dynamicScheme: darkDynamic,
                  enableDynamic: settings.useDynamicColor,
                ),
                routerConfig: AppRouter.router,
              );
            },
          );
        },
      ),
    );
  }
}
