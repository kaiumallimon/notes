import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../domain/entities/folder_entity.dart';

class FolderTile extends StatelessWidget {
  final FolderEntity? folder;
  final int noteCount;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final int? index;
  final int? items;
  final bool isGrid;

  const FolderTile({
    super.key,
    required this.folder,
    required this.noteCount,
    required this.isSelected,
    required this.onTap,
    this.onEdit,
    this.onDelete,
    this.index,
    this.items,
    this.isGrid = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isAll = folder == null;

    final color = !isAll && folder!.colorIndex > 0 && folder!.colorIndex < AppColors.folderColorPresets.length
        ? AppColors.folderColorPresets[folder!.colorIndex].resolve(theme.brightness)
        : colorScheme.primary;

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

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: isSelected
          ? colorScheme.secondaryContainer.withValues(alpha: 0.7)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: cardBorderRadius,
        side: BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          AppHaptics.selectionClick();
          onTap();
        },
        borderRadius: cardBorderRadius,
        child: isGrid ? _buildGridContent(context, color, theme, colorScheme, isAll) : _buildListContent(context, color, theme, colorScheme, isAll),
      ),
    );
  }

  Widget _buildGridContent(
    BuildContext context,
    Color color,
    ThemeData theme,
    ColorScheme colorScheme,
    bool isAll,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary.withValues(alpha: 0.16)
                      : color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isAll ? Icons.folder_copy_rounded : Icons.folder_rounded,
                  size: AppDimensions.iconStandard,
                  color: color,
                ),
              ),
              if (isSelected)
                Container(
                  padding: const EdgeInsets.all(4.0),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: colorScheme.onPrimary,
                  ),
                )
              else if (!isAll && (onEdit != null || onDelete != null))
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  tooltip: AppStrings.tooltipMore,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  onSelected: (val) {
                    if (val == 'edit') {
                      AppHaptics.lightImpact();
                      onEdit?.call();
                    } else if (val == 'delete') {
                      AppHaptics.mediumImpact();
                      onDelete?.call();
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: colorScheme.onSurface),
                          const SizedBox(width: 8),
                          const Text(AppStrings.actionEditFolder),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18, color: colorScheme.error),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.actionDelete,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isAll ? AppStrings.folderAllNotes : folder!.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                  fontSize: 16.0,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2.0),
              Text(
                '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.outline,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildListContent(
    BuildContext context,
    Color color,
    ThemeData theme,
    ColorScheme colorScheme,
    bool isAll,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: 14.0,
      ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary.withValues(alpha: 0.16)
                      : color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isAll ? Icons.folder_copy_rounded : Icons.folder_rounded,
                  size: AppDimensions.iconStandard,
                  color: color,
                ),
              ),
              AppSpacing.gapW12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAll ? AppStrings.folderAllNotes : folder!.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Container(
                  margin: const EdgeInsets.only(right: 6.0),
                  padding: const EdgeInsets.all(4.0),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: colorScheme.onPrimary,
                  ),
                ),
              if (!isAll && onEdit != null)
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: AppDimensions.iconSmall),
                  tooltip: AppStrings.actionEditFolder,
                  onPressed: () {
                    AppHaptics.lightImpact();
                    onEdit?.call();
                  },
                  visualDensity: VisualDensity.compact,
                  style: IconButton.styleFrom(
                    foregroundColor: colorScheme.onSurfaceVariant,
                  ),
                ),
              if (!isAll && onDelete != null)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: AppDimensions.iconSmall,
                    color: colorScheme.error,
                  ),
                  tooltip: AppStrings.tooltipDelete,
                  onPressed: () {
                    AppHaptics.mediumImpact();
                    onDelete?.call();
                  },
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        );
  }
}
