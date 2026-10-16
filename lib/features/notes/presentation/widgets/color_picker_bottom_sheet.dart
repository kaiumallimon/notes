import 'package:flutter/material.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';

class ColorPickerBottomSheet extends StatelessWidget {
  final int selectedColorIndex;
  final ValueChanged<int> onColorSelected;

  const ColorPickerBottomSheet({
    super.key,
    required this.selectedColorIndex,
    required this.onColorSelected,
  });

  static Future<void> show({
    required BuildContext context,
    required int selectedColorIndex,
    required ValueChanged<int> onColorSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ColorPickerBottomSheet(
        selectedColorIndex: selectedColorIndex,
        onColorSelected: onColorSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final brightness = theme.brightness;

    return SafeArea(
      child: Padding(
        padding: AppSpacing.paddingBottomSheet,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.tooltipColorPicker,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            AppSpacing.gapH16,
            SizedBox(
              height: AppDimensions.colorPickerItemSize + AppSpacing.space2,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppColors.noteColorPresets.length,
                separatorBuilder: (context, index) => AppSpacing.gapW12,
                itemBuilder: (context, index) {
                  final preset = AppColors.noteColorPresets[index];
                  final isSelected = selectedColorIndex == preset.id;
                  final itemColor = preset.id == 0
                      ? colorScheme.surfaceContainerHighest
                      : preset.resolve(brightness);

                  return InkWell(
                    onTap: () {
                      AppHaptics.selectionClick();
                      onColorSelected(preset.id);
                      Navigator.pop(context);
                    },
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: AppDimensions.colorPickerItemSize,
                      height: AppDimensions.colorPickerItemSize,
                      decoration: BoxDecoration(
                        color: itemColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.outlineVariant.withValues(alpha: 0.5),
                          width: isSelected
                              ? AppDimensions.strokeThick
                              : AppDimensions.strokeThin,
                        ),
                      ),
                      child: isSelected
                          ? Icon(
                              Icons.check_rounded,
                              size: AppDimensions.iconSmall,
                              color: colorScheme.primary,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            AppSpacing.gapH12,
          ],
        ),
      ),
    );
  }
}
