import 'package:flutter/material.dart';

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
    final theme = Theme.of(context);
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: false, // Prevent duplicate automatic drag indicator
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      clipBehavior: Clip.antiAlias,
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
    final screenHeight = MediaQuery.sizeOf(context).height;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Single Clean Top Drag Handle
            Center(
              child: Container(
                width: 36.0,
                height: 4.0,
                margin: const EdgeInsets.only(top: 12.0, bottom: 6.0),
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            ),

            // Header Title and Close
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.tooltipColorPicker,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    tooltip: AppStrings.actionClose,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            AppSpacing.gapH4,

            // Compact 3-Column Grid without dimmed overlay on the cards
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 24.0),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 10.0,
                  mainAxisSpacing: 14.0,
                ),
                itemCount: AppColors.noteColorPresets.length,
                itemBuilder: (context, index) {
                  final preset = AppColors.noteColorPresets[index];
                  final isSelected = selectedColorIndex == preset.id;
                  final solidColor = preset.id == 0
                      ? colorScheme.surfaceContainerHighest
                      : preset.resolve(brightness);

                  return GestureDetector(
                    onTap: () {
                      AppHaptics.selectionClick();
                      onColorSelected(preset.id);
                      Navigator.pop(context);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Card Preview (No dark gradient overlay)
                        Expanded(
                          child: Card(
                            elevation: 0,
                            margin: EdgeInsets.zero,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                              side: BorderSide(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant.withValues(alpha: 0.4),
                                width: isSelected ? 2.5 : 1.0,
                              ),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (preset.isImageTheme) ...[
                                  Image.asset(
                                    preset.imageAsset!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: solidColor,
                                      child: const Center(
                                        child: Icon(Icons.broken_image_outlined, size: 24),
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  Container(
                                    color: solidColor,
                                    child: preset.id == 0
                                        ? Center(
                                            child: Icon(
                                              Icons.format_color_reset_outlined,
                                              size: 24,
                                              color: colorScheme.outline,
                                            ),
                                          )
                                        : null,
                                  ),
                                ],

                                // Selection checkmark badge
                                if (isSelected)
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.25),
                                            blurRadius: 3,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.check_rounded,
                                        size: 13,
                                        color: colorScheme.onPrimary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 5.0),
                        // Clean readable label below the card
                        Text(
                          preset.name,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                            letterSpacing: 0.1,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
