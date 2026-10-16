import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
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

    // Title and body resolution:
    // If no title is provided, use the first line of the content as title (with ellipsis to prevent overflow).
    // If the note content is multilined then first line is title ellipsised and others as content.
    // If single line then it is title and in body "No Text".
    final String displayTitle;
    final String displayContent;

    if (note.title.trim().isNotEmpty) {
      displayTitle = note.title.trim();
      displayContent = note.content.trim().isNotEmpty ? note.content.trim() : 'No Text';
    } else {
      final rawLines = note.content.split('\n');
      final lines = rawLines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

      if (lines.isEmpty) {
        displayTitle = AppStrings.untitled;
        displayContent = 'No Text';
      } else if (lines.length == 1) {
        displayTitle = lines.first;
        displayContent = 'No Text';
      } else {
        displayTitle = lines.first;
        displayContent = lines.sublist(1).join('\n');
      }
    }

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
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: AppDimensions.strokeThin,
          ),
        ),
        child: InkWell(
          onTap: () {
            AppHaptics.lightImpact();
            onTap();
          },
          onLongPress: onLongPress != null
              ? () {
                  AppHaptics.mediumImpact();
                  onLongPress!();
                }
              : null,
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
                        displayTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.0,
                          color: colorScheme.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (note.isPinned)
                      IconButton(
                        icon: Icon(
                          Icons.push_pin_rounded,
                          size: AppDimensions.iconSmall,
                          color: colorScheme.primary,
                        ),
                        onPressed: () {
                          AppHaptics.lightImpact();
                          onPinTap?.call();
                        },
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

                if (displayContent.isNotEmpty) ...[
                  AppSpacing.gapH8,
                  Flexible(
                    child: Text(
                      displayContent,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: displayContent == 'No Text'
                            ? colorScheme.outline
                            : colorScheme.onSurfaceVariant,
                        fontStyle: displayContent == 'No Text'
                            ? FontStyle.italic
                            : FontStyle.normal,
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
                                Icons.folder_rounded,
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

                // Relative Timestamp footer (e.g. "Just now", "5 mins ago", "Yesterday 9:24 PM")
                Text(
                  DateFormatter.formatRelativeTime(note.updatedAt),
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
