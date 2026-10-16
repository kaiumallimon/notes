import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../tasks/presentation/widgets/add_task_bottom_sheet.dart';

class AppNavigationShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppNavigationShell({
    super.key,
    required this.navigationShell,
  });

  void _onDestinationSelected(BuildContext context, int index) {
    AppHaptics.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _onFabPressed(BuildContext context) {
    AppHaptics.lightImpact();
    if (navigationShell.currentIndex == 0) {
      context.push(AppRoutes.editor);
    } else {
      AddTaskBottomSheet.show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = AppBreakpoints.isCompact(context);
    final isNotesTab = navigationShell.currentIndex == 0;

    if (isCompact) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => _onDestinationSelected(context, index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.description_outlined, size: AppDimensions.iconStandard),
              selectedIcon: Icon(Icons.description, size: AppDimensions.iconStandard),
              label: AppStrings.navNotes,
            ),
            NavigationDestination(
              icon: Icon(Icons.check_circle_outline_rounded, size: AppDimensions.iconStandard),
              selectedIcon: Icon(Icons.check_circle_rounded, size: AppDimensions.iconStandard),
              label: AppStrings.navTasks,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          shape: const CircleBorder(),
          onPressed: () => _onFabPressed(context),
          tooltip: isNotesTab ? AppStrings.tooltipNewNote : AppStrings.tooltipNewTask,
          child: const Icon(Icons.add_rounded, size: AppDimensions.iconStandard),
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
                shape: const CircleBorder(),
                onPressed: () => _onFabPressed(context),
                tooltip: isNotesTab ? AppStrings.tooltipNewNote : AppStrings.tooltipNewTask,
                elevation: 0,
                child: const Icon(Icons.add_rounded, size: AppDimensions.iconStandard),
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.description_outlined, size: AppDimensions.iconStandard),
                selectedIcon: Icon(Icons.description, size: AppDimensions.iconStandard),
                label: Text(AppStrings.navNotes),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.check_circle_outline_rounded, size: AppDimensions.iconStandard),
                selectedIcon: Icon(Icons.check_circle_rounded, size: AppDimensions.iconStandard),
                label: Text(AppStrings.navTasks),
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
