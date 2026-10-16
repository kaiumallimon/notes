import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';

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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Checkmark button with animated container
              GestureDetector(
                onTap: onToggleDone,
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
                          LucideIcons.check,
                          size: AppDimensions.iconSmall * 0.8,
                          color: colorScheme.onPrimary,
                        )
                      : null,
                ),
              ),

              // Title, Description, and Due Date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: AppMotion.shortTransition,
                      curve: AppMotion.emphasized,
                      style: (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
                        color: isDone ? colorScheme.outline : colorScheme.onSurface,
                        decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                        decorationColor: colorScheme.outline,
                        fontWeight: isDone ? FontWeight.normal : FontWeight.w500,
                      ),
                      child: Text(task.title),
                    ),
                    if (task.description.trim().isNotEmpty) ...[
                      AppSpacing.gapH4,
                      Text(
                        task.description.trim(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDone ? colorScheme.outline.withValues(alpha: 0.8) : colorScheme.onSurfaceVariant,
                          decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (task.dueDate != null) ...[
                      AppSpacing.gapH8,
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.calendar,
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
                  LucideIcons.trash2,
                  size: AppDimensions.iconSmall,
                  color: colorScheme.outline.withValues(alpha: 0.7),
                ),
                tooltip: AppStrings.tooltipDelete,
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
