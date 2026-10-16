import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/tasks_provider.dart';

class TaskTile extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onToggleDone;
  final VoidCallback? onTap;
  final VoidCallback onDelete;
  final VoidCallback? onToggleArchive;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggleDone,
    this.onTap,
    required this.onDelete,
    this.onToggleArchive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDone = task.isDone;
    final provider = context.read<TasksProvider>();

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: isDone
          ? colorScheme.surfaceContainerLowest.withValues(alpha: 0.6)
          : colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.radiusCard,
        side: BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Main Task Header with bounded InkWell
          InkWell(
            onTap: onTap ?? onToggleDone,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16.0,
                task.hasSubtasks ? 12.0 : 8.0,
                8.0,
                task.hasSubtasks ? 10.0 : 8.0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Animated Circular Checkbox
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      AppHaptics.lightImpact();
                      onToggleDone();
                    },
                    child: AnimatedContainer(
                      duration: AppMotion.shortTransition,
                      curve: AppMotion.emphasized,
                      width: 22.0,
                      height: 22.0,
                      margin: const EdgeInsets.only(right: 12.0),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? colorScheme.primary : Colors.transparent,
                        border: Border.all(
                          color: isDone ? colorScheme.primary : colorScheme.outline,
                          width: 2.0,
                        ),
                      ),
                      child: isDone
                          ? Icon(
                              Icons.check_rounded,
                              size: 16.0,
                              color: colorScheme.onPrimary,
                            )
                          : null,
                    ),
                  ),

                  // Title and Due Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: AppMotion.shortTransition,
                          curve: AppMotion.emphasized,
                          style: (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
                            color: isDone ? colorScheme.outline : colorScheme.onSurface,
                            decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                            decorationColor: colorScheme.outline,
                            fontWeight: isDone ? FontWeight.normal : FontWeight.w600,
                          ),
                          child: Text(task.title),
                        ),
                        if (task.dueDate != null) ...[
                          AppSpacing.gapH4,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 13.0,
                                color: isDone ? colorScheme.outline : colorScheme.primary,
                              ),
                              AppSpacing.gapW4,
                              Text(
                                DateFormatter.formatNoteDate(task.dueDate!),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isDone ? colorScheme.outline : colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Subtasks Progress Badge
                  if (task.hasSubtasks) ...[
                    AppSpacing.gapW8,
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                      decoration: BoxDecoration(
                        color: isDone || task.isAllSubtasksDone
                            ? colorScheme.primaryContainer
                            : colorScheme.surfaceContainerHigh,
                        borderRadius: AppRadius.radiusFull,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (task.isAllSubtasksDone) ...[
                            Icon(
                              Icons.check_rounded,
                              size: 12.0,
                              color: isDone || task.isAllSubtasksDone
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurfaceVariant,
                            ),
                            AppSpacing.gapW4,
                          ],
                          Text(
                            '${task.completedSubtasksCount}/${task.totalSubtasksCount}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isDone || task.isAllSubtasksDone
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Archive / Restore Action Button
                  if (onToggleArchive != null)
                    IconButton(
                      icon: Icon(
                        task.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
                        size: AppDimensions.iconSmall,
                        color: colorScheme.outline.withValues(alpha: 0.7),
                      ),
                      tooltip: task.isArchived ? AppStrings.actionRestore : AppStrings.actionArchive,
                      onPressed: () {
                        AppHaptics.lightImpact();
                        onToggleArchive!();
                      },
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    ),

                  // Delete Action Button
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: AppDimensions.iconSmall,
                      color: colorScheme.outline.withValues(alpha: 0.7),
                    ),
                    tooltip: AppStrings.tooltipDelete,
                    onPressed: () {
                      AppHaptics.mediumImpact();
                      onDelete();
                    },
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ),
          ),

          // 2. Subtasks Section (Framed inside a dedicated inner card/panel)
          if (task.hasSubtasks)
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 14.0),
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer.withValues(alpha: 0.55),
                  borderRadius: AppRadius.radiusMd,
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Animated progress indicator at the top of the subtasks panel
                    if (task.totalSubtasksCount > 0)
                      TweenAnimationBuilder<double>(
                        duration: AppMotion.shortTransition,
                        curve: AppMotion.emphasized,
                        tween: Tween<double>(
                          begin: 0,
                          end: task.completedSubtasksCount / task.totalSubtasksCount,
                        ),
                        builder: (context, value, _) {
                          return LinearProgressIndicator(
                            value: value,
                            minHeight: 2.5,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              task.isAllSubtasksDone
                                  ? colorScheme.primary
                                  : colorScheme.primary.withValues(alpha: 0.75),
                            ),
                          );
                        },
                      ),

                    // Subtask items
                    for (int i = 0; i < task.subtasks.length; i++) ...[
                      Builder(
                        builder: (context) {
                          final subtask = task.subtasks[i];
                          return Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                AppHaptics.lightImpact();
                                provider.toggleSubTaskDone(task.id, subtask.id);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 20.0,
                                      height: 20.0,
                                      child: Checkbox(
                                        value: subtask.isDone,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(4.0),
                                        ),
                                        side: BorderSide(
                                          color: subtask.isDone
                                              ? colorScheme.primary
                                              : colorScheme.outline,
                                          width: 1.5,
                                        ),
                                        onChanged: (_) {
                                          AppHaptics.lightImpact();
                                          provider.toggleSubTaskDone(task.id, subtask.id);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 10.0),
                                    Expanded(
                                      child: Text(
                                        subtask.title,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: subtask.isDone || isDone
                                              ? colorScheme.outline
                                              : colorScheme.onSurface,
                                          decoration: subtask.isDone || isDone
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                          decorationColor: colorScheme.outline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      if (i < task.subtasks.length - 1)
                        Divider(
                          height: 1,
                          thickness: 0.5,
                          indent: 42.0,
                          endIndent: 12.0,
                          color: colorScheme.outlineVariant.withValues(alpha: 0.2),
                        ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
