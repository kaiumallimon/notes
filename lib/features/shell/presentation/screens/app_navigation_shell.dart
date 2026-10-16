import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../tasks/presentation/widgets/add_task_bottom_sheet.dart';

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

  void _onFabPressed(BuildContext context) {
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
              icon: Icon(LucideIcons.fileText, size: AppDimensions.iconStandard),
              label: AppStrings.navNotes,
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.checkSquare, size: AppDimensions.iconStandard),
              label: AppStrings.navTasks,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _onFabPressed(context),
          tooltip: isNotesTab ? AppStrings.tooltipNewNote : AppStrings.tooltipNewTask,
          child: const Icon(LucideIcons.plus, size: AppDimensions.iconStandard),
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
                onPressed: () => _onFabPressed(context),
                tooltip: isNotesTab ? AppStrings.tooltipNewNote : AppStrings.tooltipNewTask,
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
                icon: Icon(LucideIcons.checkSquare, size: AppDimensions.iconStandard),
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
