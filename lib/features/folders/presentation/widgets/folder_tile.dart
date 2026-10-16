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

  const FolderTile({
    super.key,
    required this.folder,
    required this.noteCount,
    required this.isSelected,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isAll = folder == null;

    final color = !isAll && folder!.colorIndex > 0 && folder!.colorIndex < AppColors.folderColorPresets.length
        ? AppColors.folderColorPresets[folder!.colorIndex].resolve(theme.brightness)
        : colorScheme.primary;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: isSelected
          ? colorScheme.secondaryContainer.withValues(alpha: 0.7)
          : colorScheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.radiusCard,
        side: BorderSide.none,
      ),
      child: InkWell(
        onTap: () {
          AppHaptics.selectionClick();
          onTap();
        },
        borderRadius: AppRadius.radiusCard,
        child: Padding(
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
        ),
      ),
    );
  }
}
