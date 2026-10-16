import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../folders/presentation/providers/folders_provider.dart';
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
    final contentText = note.content.trim().isNotEmpty ? note.content : '';

    // Folder badge name (if assigned)
    String? folderName;
    if (note.folderId != null) {
      final foldersProvider = context.watch<FoldersProvider>();
      try {
        folderName = foldersProvider.folders.firstWhere((f) => f.id == note.folderId).name;
      } catch (_) {
        folderName = null;
      }
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.cardMinHeight,
        maxHeight: AppDimensions.cardMaxHeight,
      ),
      child: Card(
        color: resolvedColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusCard,
          side: BorderSide(
            color: note.isPinned
                ? colorScheme.primary.withValues(alpha: 0.7)
                : colorScheme.outlineVariant.withValues(alpha: 0.4),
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

                if (contentText.isNotEmpty) ...[
                  AppSpacing.gapH8,
                  Flexible(
                    child: Text(
                      contentText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],

                // Metadata: Folder pill or Tags (if any)
                if (folderName != null || note.tags.isNotEmpty) ...[
                  AppSpacing.gapH8,
                  Wrap(
                    spacing: AppSpacing.space1,
                    runSpacing: AppSpacing.space1,
                    children: [
                      if (folderName != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                            borderRadius: AppRadius.radiusFull,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.folder,
                                size: AppDimensions.iconSmall * 0.7,
                                color: colorScheme.onPrimaryContainer,
                              ),
                              AppSpacing.gapW4,
                              Text(
                                folderName,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ...note.tags.take(2).map((tag) {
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
                      }),
                    ],
                  ),
                ],

                AppSpacing.gapH8,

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
      ),
    );
  }
}
