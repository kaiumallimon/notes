import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settingsProvider = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: AppDimensions.iconStandard),
          tooltip: AppStrings.tooltipBack,
          onPressed: () => context.pop(),
        ),
        title: const Text(AppStrings.titleSettings),
      ),
      body: ListView(
        padding: AppSpacing.paddingScreen,
        children: [
          // Section: Appearance
          _buildSectionHeader(context, AppStrings.settingsSectionAppearance),
          Card(
            child: Padding(
              padding: AppSpacing.paddingCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.settingsThemeMode,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  AppSpacing.gapH12,
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(AppStrings.settingsThemeSystem),
                        icon: Icon(LucideIcons.sunMoon, size: AppDimensions.iconSmall),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(AppStrings.settingsThemeLight),
                        icon: Icon(LucideIcons.sun, size: AppDimensions.iconSmall),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(AppStrings.settingsThemeDark),
                        icon: Icon(LucideIcons.moon, size: AppDimensions.iconSmall),
                      ),
                    ],
                    selected: {settingsProvider.themeMode},
                    onSelectionChanged: (selected) {
                      settingsProvider.setThemeMode(selected.first);
                    },
                  ),
                  AppSpacing.gapH16,
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(LucideIcons.palette, size: AppDimensions.iconStandard),
                    title: const Text(AppStrings.settingsDynamicColor),
                    subtitle: Text(
                      AppStrings.settingsDynamicColorSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: settingsProvider.useDynamicColor,
                    onChanged: settingsProvider.setUseDynamicColor,
                  ),
                ],
              ),
            ),
          ),

          AppSpacing.gapH24,

          // Section: Display & Layout
          _buildSectionHeader(context, AppStrings.settingsSectionLayout),
          Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  secondary: Icon(
                    settingsProvider.isGridView ? LucideIcons.layoutGrid : LucideIcons.list,
                    size: AppDimensions.iconStandard,
                  ),
                  title: const Text(AppStrings.settingsLayoutMode),
                  subtitle: Text(
                    settingsProvider.isGridView
                        ? AppStrings.settingsLayoutGrid
                        : AppStrings.settingsLayoutList,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  value: settingsProvider.isGridView,
                  onChanged: (_) => settingsProvider.toggleGridView(),
                ),
              ],
            ),
          ),

          AppSpacing.gapH24,

          // Section: Storage & Privacy
          _buildSectionHeader(context, AppStrings.settingsSectionStorage),
          Card(
            child: ListTile(
              leading: const Icon(LucideIcons.shieldCheck, size: AppDimensions.iconStandard),
              title: const Text(AppStrings.settingsStorageLocal),
              subtitle: Text(
                AppStrings.settingsStorageLocalSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),

          AppSpacing.gapH24,

          // Section: About
          _buildSectionHeader(context, AppStrings.settingsSectionAbout),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(LucideIcons.info, size: AppDimensions.iconStandard),
                  title: const Text(AppStrings.settingsVersionLabel),
                  trailing: Text(
                    AppStrings.settingsVersionValue,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(LucideIcons.sparkles, size: AppDimensions.iconStandard),
                  title: const Text(AppStrings.settingsDesignSystem),
                  trailing: Text(
                    AppStrings.settingsDesignSystemValue,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ),
          ),

          AppSpacing.gapH32,
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.space2,
        bottom: AppSpacing.space2,
      ),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
