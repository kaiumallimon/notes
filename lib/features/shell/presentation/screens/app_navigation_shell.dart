import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';

class AppNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppNavigationShell({
    super.key,
    required this.navigationShell,
  });

  void _onDestinationSelected(BuildContext context, int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = AppBreakpoints.isCompact(context);
    final showFab = navigationShell.currentIndex == 0;

    if (isCompact) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => _onDestinationSelected(context, index),
          destinations: const [
            NavigationDestination(
              icon: Icon(LucideIcons.fileText, size: AppDimensions.iconStandard),
              label: AppStrings.navNotes,
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.archive, size: AppDimensions.iconStandard),
              label: AppStrings.navArchive,
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.settings, size: AppDimensions.iconStandard),
              label: AppStrings.navSettings,
            ),
          ],
        ),
        floatingActionButton: AnimatedScale(
          scale: showFab ? 1.0 : 0.0,
          duration: AppMotion.shortTransition,
          curve: AppMotion.emphasized,
          child: showFab
              ? FloatingActionButton(
                  onPressed: () => context.push(AppRoutes.editor),
                  tooltip: AppStrings.tooltipNewNote,
                  child: const Icon(LucideIcons.plus, size: AppDimensions.iconStandard),
                )
              : const SizedBox.shrink(),
        ),
      );
    }

    // Adaptive Medium & Expanded layout with persistent Navigation Rail
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => _onDestinationSelected(context, index),
            labelType: NavigationRailLabelType.selected,
            leading: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space4),
              child: FloatingActionButton(
                onPressed: () => context.push(AppRoutes.editor),
                tooltip: AppStrings.tooltipNewNote,
                elevation: 0,
                child: const Icon(LucideIcons.plus, size: AppDimensions.iconStandard),
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(LucideIcons.fileText, size: AppDimensions.iconStandard),
                label: Text(AppStrings.navNotes),
              ),
              NavigationRailDestination(
                icon: Icon(LucideIcons.archive, size: AppDimensions.iconStandard),
                label: Text(AppStrings.navArchive),
              ),
              NavigationRailDestination(
                icon: Icon(LucideIcons.settings, size: AppDimensions.iconStandard),
                label: Text(AppStrings.navSettings),
              ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}
