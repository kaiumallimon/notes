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
import 'rich_content_controller.dart';

class NoteCard extends StatelessWidget {
  final int? index;
  final int? items;
  final NoteEntity note;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onPinTap;

  const NoteCard({
    this.index,
    this.items,
    super.key,
    required this.note,
    required this.onTap,
    this.onLongPress,
    this.onPinTap,
  });

  static TextAlign _parseTextAlign(String align) {
    switch (align) {
      case 'center':
        return TextAlign.center;
      case 'right':
        return TextAlign.right;
      case 'justify':
        return TextAlign.justify;
      case 'left':
      default:
        return TextAlign.left;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brightness = theme.brightness;

    // Resolve note color tint or fallback to surfaceContainerLow
    final preset =
        AppColors.noteColorPresets[note.colorIndex.clamp(0, AppColors.noteColorPresets.length - 1)];
    final resolvedColor = preset.id == 0
        ? colorScheme.surfaceContainerLow
        : preset.resolve(brightness);
    final textColor = preset.resolveTextColor(theme);
    final secondaryTextColor = preset.resolveSecondaryTextColor(theme);

    // Title and body resolution:
    // If no title is provided, use the first line of the content as title (with ellipsis to prevent overflow).
    // If the note content is multilined then first line is title ellipsised and others as content.
    // If single line then it is title and in body "No Text".
    final String displayTitle;
    final String displayContent;

    final visibleContent = RichContentController.getVisibleText(note.content);

    if (note.title.trim().isNotEmpty) {
      displayTitle = note.title.trim();
      displayContent = visibleContent.trim().isNotEmpty ? visibleContent.trim() : 'No Text';
    } else {
      final rawLines = visibleContent.split('\n');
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

    final BorderRadius cardBorderRadius;
    if (index != null && items != null && items! > 1) {
      final isTopLeft = index == 0;
      final isTopRight = index == 1;
      final isBottomLeft = (items! % 2 == 0) ? (index == items! - 2) : (index == items! - 1);
      final isBottomRight = (items! % 2 == 0) ? (index == items! - 1) : (index == items! - 2);

      cardBorderRadius = BorderRadius.only(
        topLeft: isTopLeft ? const Radius.circular(AppRadius.card) : Radius.zero,
        topRight: isTopRight ? const Radius.circular(AppRadius.card) : Radius.zero,
        bottomLeft: isBottomLeft ? const Radius.circular(AppRadius.card) : Radius.zero,
        bottomRight: isBottomRight ? const Radius.circular(AppRadius.card) : Radius.zero,
      );
    } else {
      cardBorderRadius = AppRadius.radiusCard;
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.cardMinHeight,
        maxHeight: AppDimensions.cardMaxHeight,
      ),
      child: Card(
        color: preset.isImageTheme ? Colors.black : resolvedColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: cardBorderRadius,
          side: BorderSide.none,
        ),
        child: Stack(
          children: [
            if (preset.isImageTheme) ...[
              Positioned.fill(child: Image.asset(preset.imageAsset!, fit: BoxFit.cover)),
              Positioned.fill(
                child: Container(color: preset.scrimColor.withValues(alpha: preset.scrimOpacity)),
              ),
            ],
            InkWell(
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
              borderRadius: cardBorderRadius,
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
                              color: textColor,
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
                              color: preset.isImageTheme ? textColor : colorScheme.primary,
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
                          textAlign: _parseTextAlign(note.alignment),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: displayContent == 'No Text'
                                ? secondaryTextColor.withValues(alpha: 0.7)
                                : (preset.isImageTheme
                                      ? textColor.withValues(alpha: 0.9)
                                      : colorScheme.onSurfaceVariant),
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
                                color: preset.isImageTheme
                                    ? (preset.overrideBrightness == Brightness.dark
                                          ? Colors.white.withValues(alpha: 0.2)
                                          : Colors.black.withValues(alpha: 0.12))
                                    : colorScheme.primaryContainer.withValues(alpha: 0.6),
                                borderRadius: AppRadius.radiusFull,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.folder_rounded,
                                    size: AppDimensions.iconSmall * 0.7,
                                    color: preset.isImageTheme
                                        ? textColor
                                        : colorScheme.onPrimaryContainer,
                                  ),
                                  AppSpacing.gapW4,
                                  Text(
                                    folderName,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: preset.isImageTheme
                                          ? textColor
                                          : colorScheme.onPrimaryContainer,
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
                                color: preset.isImageTheme
                                    ? (preset.overrideBrightness == Brightness.dark
                                          ? Colors.white.withValues(alpha: 0.15)
                                          : Colors.black.withValues(alpha: 0.08))
                                    : colorScheme.surfaceContainerHighest.withValues(alpha: 0.8),
                                borderRadius: AppRadius.radiusFull,
                              ),
                              child: Text(
                                '#$tag',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: preset.isImageTheme
                                      ? secondaryTextColor
                                      : colorScheme.onSurfaceVariant,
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
                      style: theme.textTheme.bodySmall?.copyWith(color: secondaryTextColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
