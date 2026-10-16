import 'package:animations/animations.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_motion.dart';
import '../../features/folders/presentation/screens/folders_screen.dart';
import '../../features/notes/domain/entities/note_entity.dart';
import '../../features/notes/presentation/screens/archive_screen.dart';
import '../../features/notes/presentation/screens/note_editor_screen.dart';
import '../../features/notes/presentation/screens/notes_home_screen.dart';
import '../../features/notes/presentation/screens/search_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/shell/presentation/screens/app_navigation_shell.dart';
import '../../features/tasks/domain/entities/task_entity.dart';
import '../../features/tasks/presentation/screens/archived_tasks_screen.dart';
import '../../features/tasks/presentation/screens/task_editor_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import 'app_routes.dart';

/// App-wide GoRouter with Material 3 persistent StatefulShellRoute
/// and SharedAxis / FadeThrough page transitions.
abstract final class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'rootNav');

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.notes,
    routes: [
      // Persistent Shell Route hosting Bottom Navigation Bar with linear PageView transition
      StatefulShellRoute(
        builder: (context, state, navigationShell) {
          return AppNavigationShell(navigationShell: navigationShell);
        },
        navigatorContainerBuilder: (context, navigationShell, children) {
          return AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          // Tab 0: Notes
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.notes,
                name: AppRoutes.notesName,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: NotesHomeScreen(),
                ),
              ),
            ],
          ),

          // Tab 1: Tasks
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.tasks,
                name: AppRoutes.tasksName,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: TasksScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Full-screen overlay routes (accessed via actions or more options menu)
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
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
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.taskEditor,
        name: AppRoutes.taskEditorName,
        pageBuilder: (context, state) {
          final task = state.extra as TaskEntity?;
          return CustomTransitionPage(
            key: state.pageKey,
            child: TaskEditorScreen(initialTask: task),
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
        parentNavigatorKey: rootNavigatorKey,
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
        parentNavigatorKey: rootNavigatorKey,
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
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.archivedTasks,
        name: AppRoutes.archivedTasksName,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ArchivedTasksScreen(),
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
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.folders,
        name: AppRoutes.foldersName,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const FoldersScreen(),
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
        parentNavigatorKey: rootNavigatorKey,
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

/// Smooth M3 linear PageView branch container for bottom navigation
class AnimatedBranchContainer extends StatefulWidget {
  final int currentIndex;
  final List<Widget> children;

  const AnimatedBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  @override
  State<AnimatedBranchContainer> createState() => _AnimatedBranchContainerState();
}

class _AnimatedBranchContainerState extends State<AnimatedBranchContainer> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.currentIndex);
  }

  @override
  void didUpdateWidget(covariant AnimatedBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _pageController.animateToPage(
        widget.currentIndex,
        duration: AppMotion.standardTransition,
        curve: AppMotion.emphasized,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: widget.children,
    );
  }
}
