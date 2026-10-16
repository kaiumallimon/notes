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

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggleDone,
    this.onTap,
    required this.onDelete,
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
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusCard,
        side: BorderSide(
          color: isDone
              ? colorScheme.outlineVariant.withValues(alpha: 0.3)
              : colorScheme.outlineVariant.withValues(alpha: 0.6),
          width: AppDimensions.strokeThin,
        ),
      ),
      child: InkWell(
        onTap: onTap ?? onToggleDone,
        borderRadius: AppRadius.radiusCard,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space3,
            vertical: AppSpacing.space3,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Checkmark button with animated container
                  GestureDetector(
                    onTap: () {
                      AppHaptics.lightImpact();
                      onToggleDone();
                    },
                    child: AnimatedContainer(
                      duration: AppMotion.shortTransition,
                      curve: AppMotion.emphasized,
                      width: AppDimensions.minTouchTarget * 0.55,
                      height: AppDimensions.minTouchTarget * 0.55,
                      margin: const EdgeInsets.only(top: 2, right: AppSpacing.space3),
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
                              size: AppDimensions.iconSmall * 0.8,
                              color: colorScheme.onPrimary,
                            )
                          : null,
                    ),
                  ),

                  // Title, Subtasks Badge, and Due Date
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AnimatedDefaultTextStyle(
                                duration: AppMotion.shortTransition,
                                curve: AppMotion.emphasized,
                                style: (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
                                  color: isDone ? colorScheme.outline : colorScheme.onSurface,
                                  decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                                  decorationColor: colorScheme.outline,
                                  fontWeight: isDone ? FontWeight.normal : FontWeight.w600,
                                ),
                                child: Text(task.title),
                              ),
                            ),
                            if (task.hasSubtasks) ...[
                              AppSpacing.gapW8,
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? colorScheme.surfaceContainerHighest
                                      : colorScheme.secondaryContainer,
                                  borderRadius: AppRadius.radiusFull,
                                ),
                                child: Text(
                                  '${task.completedSubtasksCount}/${task.totalSubtasksCount}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isDone
                                        ? colorScheme.outline
                                        : colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),

                        if (task.dueDate != null) ...[
                          AppSpacing.gapH4,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: AppDimensions.iconSmall * 0.75,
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

                  // Delete button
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
                  ),
                ],
              ),

              // Subtasks list (if any)
              if (task.hasSubtasks) ...[
                AppSpacing.gapH8,
                Padding(
                  padding: const EdgeInsets.only(left: 32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final subtask in task.subtasks)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: InkWell(
                            borderRadius: AppRadius.radiusSm,
                            onTap: () {
                              AppHaptics.lightImpact();
                              provider.toggleSubTaskDone(task.id, subtask.id);
                            },
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: Checkbox(
                                    value: subtask.isDone,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (_) {
                                      AppHaptics.lightImpact();
                                      provider.toggleSubTaskDone(task.id, subtask.id);
                                    },
                                  ),
                                ),
                                AppSpacing.gapW8,
                                Expanded(
                                  child: Text(
                                    subtask.title,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: subtask.isDone || isDone
                                          ? colorScheme.outline
                                          : colorScheme.onSurfaceVariant,
                                      decoration: subtask.isDone || isDone
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
