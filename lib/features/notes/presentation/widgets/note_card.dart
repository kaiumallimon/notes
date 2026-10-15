import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/note_entity.dart';

class NoteCard extends StatelessWidget {
  final NoteEntity note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onPinTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.onPinTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brightness = theme.brightness;

    // Resolve note color tint or fallback to surfaceContainerLow
    final preset = AppColors.noteColorPresets[note.colorIndex.clamp(0, AppColors.noteColorPresets.length - 1)];
    final resolvedColor = preset.id == 0
        ? colorScheme.surfaceContainerLow
        : preset.resolve(brightness);

    final titleText = note.title.trim().isNotEmpty ? note.title : AppStrings.untitled;
    final contentText = note.content.trim().isNotEmpty ? note.content : AppStrings.emptyContent;

    return Card(
      color: resolvedColor,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusCard,
        side: BorderSide(
          color: note.isPinned ? colorScheme.primary.withValues(alpha: 0.6) : colorScheme.outlineVariant.withValues(alpha: 0.4),
          width: note.isPinned ? AppDimensions.strokeMedium : AppDimensions.strokeThin,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: AppRadius.radiusCard,
        child: Padding(
          padding: AppSpacing.paddingCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title row with optional pin icon
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      titleText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.isPinned)
                    IconButton(
                      icon: Icon(
                        LucideIcons.pin,
                        size: AppDimensions.iconSmall,
                        color: colorScheme.primary,
                      ),
                      onPressed: onPinTap,
                      visualDensity: VisualDensity.compact,
                      tooltip: AppStrings.tooltipPin,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: AppDimensions.iconStandard,
                        minHeight: AppDimensions.iconStandard,
                      ),
                    ),
                ],
              ),

              AppSpacing.gapH8,

              // Content snippet
              Text(
                contentText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),

              // Tags (if any)
              if (note.tags.isNotEmpty) ...[
                AppSpacing.gapH12,
                Wrap(
                  spacing: AppSpacing.space1,
                  runSpacing: AppSpacing.space1,
                  children: note.tags.take(3).map((tag) {
                    return Container(
                      padding: AppSpacing.paddingChips,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.8),
                        borderRadius: AppRadius.radiusFull,
                      ),
                      child: Text(
                        '#$tag',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],

              AppSpacing.gapH12,

              // Timestamp footer
              Text(
                DateFormatter.formatNoteDate(note.updatedAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
