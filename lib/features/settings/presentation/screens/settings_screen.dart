import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_segmented_button.dart';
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
        title: const Text(AppStrings.titleSettings),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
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
                  AppSegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(AppStrings.settingsThemeSystem),
                        icon: Icon(Icons.brightness_auto_outlined, size: AppDimensions.iconSmall),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(AppStrings.settingsThemeLight),
                        icon: Icon(Icons.light_mode_outlined, size: AppDimensions.iconSmall),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(AppStrings.settingsThemeDark),
                        icon: Icon(Icons.dark_mode_outlined, size: AppDimensions.iconSmall),
                      ),
                    ],
                    selected: {settingsProvider.themeMode},
                    onSelectionChanged: (selected) {
                      AppHaptics.selectionClick();
                      settingsProvider.setThemeMode(selected.first);
                    },
                  ),
                  AppSpacing.gapH16,
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.palette_outlined, size: AppDimensions.iconStandard),
                    title: const Text(AppStrings.settingsDynamicColor),
                    subtitle: Text(
                      AppStrings.settingsDynamicColorSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: settingsProvider.useDynamicColor,
                    onChanged: (val) {
                      AppHaptics.selectionClick();
                      settingsProvider.setUseDynamicColor(val);
                    },
                  ),

                  // Static Primary Colors - Smoothly revealed only when Dynamic Colors is disabled
                  AnimatedSize(
                    duration: AppMotion.standardTransition,
                    curve: AppMotion.emphasizedDecelerate,
                    child: AnimatedOpacity(
                      opacity: !settingsProvider.useDynamicColor ? 1.0 : 0.0,
                      duration: AppMotion.shortTransition,
                      curve: AppMotion.standard,
                      child: !settingsProvider.useDynamicColor
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(height: 24),
                                Row(
                                  children: [
                                    Text(
                                      'Primary Color Theme',
                                      style: theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: settingsProvider.primaryColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                                AppSpacing.gapH12,
                                Wrap(
                                  spacing: AppSpacing.space3,
                                  runSpacing: AppSpacing.space3,
                                  children: AppColors.customPrimaryColors.map((color) {
                                    final isSelected = settingsProvider.primaryColorValue == color.toARGB32();
                                    return GestureDetector(
                                      onTap: () {
                                        AppHaptics.selectionClick();
                                        settingsProvider.setPrimaryColor(color.toARGB32());
                                      },
                                      child: AnimatedContainer(
                                        duration: AppMotion.shortTransition,
                                        curve: AppMotion.emphasized,
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: color,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isSelected
                                                ? colorScheme.onSurface
                                                : Colors.transparent,
                                            width: isSelected ? 3.0 : 0.0,
                                          ),
                                          boxShadow: [
                                            if (isSelected)
                                              BoxShadow(
                                                color: color.withValues(alpha: 0.4),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                          ],
                                        ),
                                        child: isSelected
                                            ? const Center(
                                                child: Icon(
                                                  Icons.check_rounded,
                                                  color: Colors.white,
                                                  size: AppDimensions.iconSmall,
                                                ),
                                              )
                                            : null,
                                      ),
                                    );
                                  }).toList(),
                                ),
                                AppSpacing.gapH8,
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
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
                    settingsProvider.isGridView ? Icons.grid_view_rounded : Icons.view_agenda_outlined,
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
                  onChanged: (_) {
                    AppHaptics.selectionClick();
                    settingsProvider.toggleGridView();
                  },
                ),
              ],
            ),
          ),

          AppSpacing.gapH24,

          // Section: Storage & Privacy
          _buildSectionHeader(context, AppStrings.settingsSectionStorage),
          Card(
            child: ListTile(
              leading: const Icon(Icons.security_outlined, size: AppDimensions.iconStandard),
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
                  leading: const Icon(Icons.info_outline, size: AppDimensions.iconStandard),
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
                  leading: const Icon(Icons.auto_awesome_outlined, size: AppDimensions.iconStandard),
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
