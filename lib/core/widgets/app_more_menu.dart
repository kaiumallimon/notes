import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_dimensions.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../router/app_routes.dart';
import '../strings/app_strings.dart';

/// Reusable Material 3 More Options (three-dot) menu for app bars.
/// Houses Archive and Settings destinations.
class AppMoreMenu extends StatelessWidget {
  const AppMoreMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopupMenuButton<String>(
      icon: const Icon(LucideIcons.ellipsisVertical, size: AppDimensions.iconStandard),
      tooltip: AppStrings.tooltipMore,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.radiusMd,
      ),
      clipBehavior: Clip.antiAlias,
      menuPadding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: AppDimensions.popupMenuMinWidth,
      ),
      color: colorScheme.surfaceContainerHigh,
      elevation: 2,
      onSelected: (value) {
        switch (value) {
          case 'archive':
            context.push(AppRoutes.archive);
            break;
          case 'settings':
            context.push(AppRoutes.settings);
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'archive',
          child: Row(
            children: [
              Icon(
                LucideIcons.archive,
                size: AppDimensions.iconSmall,
                color: colorScheme.onSurfaceVariant,
              ),
              AppSpacing.gapW12,
              Text(
                AppStrings.titleArchive,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'settings',
          child: Row(
            children: [
              Icon(
                LucideIcons.settings,
                size: AppDimensions.iconSmall,
                color: colorScheme.onSurfaceVariant,
              ),
              AppSpacing.gapW12,
              Text(
                AppStrings.titleSettings,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
