import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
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

    final color = !isAll && folder!.colorIndex > 0 && folder!.colorIndex < AppColors.noteColorPresets.length
        ? AppColors.noteColorPresets[folder!.colorIndex].resolve(theme.brightness)
        : colorScheme.primary;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: isSelected
          ? colorScheme.secondaryContainer.withValues(alpha: 0.7)
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusCard,
        side: BorderSide(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.outlineVariant.withValues(alpha: 0.5),
          width: isSelected ? AppDimensions.strokeMedium : AppDimensions.strokeThin,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.radiusCard,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space4,
            vertical: AppSpacing.space3,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isAll ? LucideIcons.layers : LucideIcons.folder,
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
                    ),
                    AppSpacing.gapH4,
                    Text(
                      '$noteCount ${noteCount == 1 ? 'note' : 'notes'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.space2),
                  child: Icon(
                    LucideIcons.check,
                    size: AppDimensions.iconSmall,
                    color: colorScheme.primary,
                  ),
                ),
              if (!isAll && onEdit != null)
                IconButton(
                  icon: const Icon(LucideIcons.pencil, size: AppDimensions.iconSmall),
                  tooltip: AppStrings.actionEditFolder,
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                ),
              if (!isAll && onDelete != null)
                IconButton(
                  icon: Icon(
                    LucideIcons.trash2,
                    size: AppDimensions.iconSmall,
                    color: colorScheme.error,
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
