import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_more_menu.dart';
import '../../../notes/presentation/widgets/confirmation_dialog.dart';
import '../../../notes/presentation/widgets/empty_notes_view.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/tasks_provider.dart';
import '../widgets/add_task_bottom_sheet.dart';
import '../widgets/task_tile.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.snackbarTaskDeleted),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.watch<TasksProvider>();

    final upcomingTasks = provider.upcomingTasks;
    final doneTasks = provider.doneTasks;
    final hasTasks = upcomingTasks.isNotEmpty || doneTasks.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.titleTasks,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        actions: const [
          AppMoreMenu(),
          AppSpacing.gapW8,
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : !hasTasks
              ? EmptyNotesView(
                  icon: Icons.checklist_rounded,
                  title: AppStrings.emptyTasksTitle,
                  subtitle: AppStrings.emptyTasksSubtitle,
                  action: FilledButton.icon(
                    onPressed: () {
                      AppHaptics.lightImpact();
                      AddTaskBottomSheet.show(context);
                    },
                    icon: const Icon(Icons.add_rounded, size: AppDimensions.iconSmall),
                    label: const Text(AppStrings.actionAddTask),
                  ),
                )
              : CustomScrollView(
                  physics: const SmoothMaterialScrollPhysics(),
                  slivers: [
                    const SliverToBoxAdapter(child: AppSpacing.gapH8),

                    // 1. Upcoming Tasks Section
                    if (upcomingTasks.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: AppSpacing.space4,
                            right: AppSpacing.space4,
                            top: AppSpacing.space2,
                            bottom: AppSpacing.space2,
                          ),
                          child: Row(
                            children: [
                              Text(
                                AppStrings.sectionUpcoming,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              AppSpacing.gapW8,
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${upcomingTasks.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: AppSpacing.paddingScreenHorizontal,
                        sliver: SliverList.separated(
                          itemCount: upcomingTasks.length,
                          separatorBuilder: (context, index) => AppSpacing.gapH8,
                          itemBuilder: (context, index) {
                            final task = upcomingTasks[index];
                            return TaskTile(
                              task: task,
                              onToggleDone: () => provider.toggleTaskDone(task.id),
                              onTap: () => AddTaskBottomSheet.show(context, initialTask: task),
                              onDelete: () => _confirmDeleteTask(context, task),
                            );
                          },
                        ),
                      ),
                    ],

                    // 2. Completed Tasks Section (Moved to Bottom)
                    if (doneTasks.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: AppSpacing.space4,
                            right: AppSpacing.space4,
                            top: AppSpacing.space5,
                            bottom: AppSpacing.space2,
                          ),
                          child: Row(
                            children: [
                              Text(
                                AppStrings.sectionCompleted,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.outline,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              AppSpacing.gapW8,
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${doneTasks.length}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.outline,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: AppSpacing.paddingScreenHorizontal,
                        sliver: SliverList.separated(
                          itemCount: doneTasks.length,
                          separatorBuilder: (context, index) => AppSpacing.gapH8,
                          itemBuilder: (context, index) {
                            final task = doneTasks[index];
                            return TaskTile(
                              task: task,
                              onToggleDone: () => provider.toggleTaskDone(task.id),
                              onTap: () => AddTaskBottomSheet.show(context, initialTask: task),
                              onDelete: () => _confirmDeleteTask(context, task),
                            );
                          },
                        ),
                      ),
                    ],

                    const SliverToBoxAdapter(
                      child: AppSpacing.gapH48,
                    ),
                  ],
                ),
    );
  }
}
