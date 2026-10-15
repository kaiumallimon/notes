import 'package:animations/animations.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_motion.dart';
import '../../features/notes/domain/entities/note_entity.dart';
import '../../features/notes/presentation/screens/archive_screen.dart';
import '../../features/notes/presentation/screens/note_editor_screen.dart';
import '../../features/notes/presentation/screens/notes_home_screen.dart';
import '../../features/notes/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'app_routes.dart';

/// App-wide GoRouter with Material 3 SharedAxis and FadeThrough page transitions.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.notes,
    routes: [
      GoRoute(
        path: AppRoutes.notes,
        name: AppRoutes.notesName,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const NotesHomeScreen(),
          transitionDuration: AppMotion.standardTransition,
          reverseTransitionDuration: AppMotion.shortTransition,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeThroughTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.editor,
        name: AppRoutes.editorName,
        pageBuilder: (context, state) {
          final note = state.extra as NoteEntity?;
          return CustomTransitionPage(
            key: state.pageKey,
            child: NoteEditorScreen(initialNote: note),
            transitionDuration: AppMotion.standardTransition,
            reverseTransitionDuration: AppMotion.shortTransition,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SharedAxisTransition(
                animation: animation,
                secondaryAnimation: secondaryAnimation,
                transitionType: SharedAxisTransitionType.scaled,
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: AppRoutes.search,
        name: AppRoutes.searchName,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SearchScreen(),
          transitionDuration: AppMotion.standardTransition,
          reverseTransitionDuration: AppMotion.shortTransition,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.vertical,
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.archive,
        name: AppRoutes.archiveName,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ArchiveScreen(),
          transitionDuration: AppMotion.standardTransition,
          reverseTransitionDuration: AppMotion.shortTransition,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.horizontal,
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: AppRoutes.settingsName,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SettingsScreen(),
          transitionDuration: AppMotion.standardTransition,
          reverseTransitionDuration: AppMotion.shortTransition,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SharedAxisTransition(
              animation: animation,
              secondaryAnimation: secondaryAnimation,
              transitionType: SharedAxisTransitionType.horizontal,
              child: child,
            );
          },
        ),
      ),
    ],
  );
}
