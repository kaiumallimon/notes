import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../notes/presentation/widgets/confirmation_dialog.dart';
import '../../../notes/presentation/widgets/empty_notes_view.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/tasks_provider.dart';
import '../widgets/task_tile.dart';

class ArchivedTasksScreen extends StatelessWidget {
  const ArchivedTasksScreen({super.key});

  Future<void> _confirmDeleteTask(BuildContext context, TaskEntity task) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: AppStrings.dialogDeleteTaskTitle,
      message: AppStrings.dialogDeleteTaskMessage,
      confirmLabel: AppStrings.actionDelete,
      isDestructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<TasksProvider>().deleteTask(task.id);
      AppSnackBar.show(
        context,
        message: AppStrings.snackbarTaskDeleted,
        icon: Icons.delete_outline_rounded,
      );
    }
  }

  void _restoreTask(BuildContext context, TaskEntity task) {
    AppHaptics.lightImpact();
    context.read<TasksProvider>().toggleArchiveTask(task.id);
    AppSnackBar.show(
      context,
      message: AppStrings.snackbarTaskRestored,
      icon: Icons.unarchive_outlined,
      actionLabel: AppStrings.actionUndo,
      onAction: () {
        AppHaptics.lightImpact();
        context.read<TasksProvider>().toggleArchiveTask(task.id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<TasksProvider>();
    final archivedTasks = provider.archivedTasks;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.titleArchivedTasks,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      body: archivedTasks.isEmpty
          ? const EmptyNotesView(
              icon: Icons.archive_outlined,
              title: AppStrings.emptyArchivedTasksTitle,
              subtitle: AppStrings.emptyArchivedTasksSubtitle,
            )
          : CustomScrollView(
              physics: const SmoothMaterialScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: AppSpacing.gapH8),
                SliverPadding(
                  padding: AppSpacing.paddingScreenHorizontal,
                  sliver: SliverList.separated(
                    itemCount: archivedTasks.length,
                    separatorBuilder: (context, index) => AppSpacing.gapH8,
                    itemBuilder: (context, index) {
                      final task = archivedTasks[index];
                      return TaskTile(
                        task: task,
                        onToggleDone: () => provider.toggleTaskDone(task.id),
                        onTap: () => context.push(AppRoutes.taskEditor, extra: task),
                        onDelete: () => _confirmDeleteTask(context, task),
                        onToggleArchive: () => _restoreTask(context, task),
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(
                  child: AppSpacing.gapH48,
                ),
              ],
            ),
    );
  }
}
