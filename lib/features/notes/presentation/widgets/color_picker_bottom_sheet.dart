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
          maxHeight: screenHeight * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Drag Handle
            Center(
              child: Container(
                width: 36.0,
                height: 4.0,
                margin: const EdgeInsets.only(top: 12.0, bottom: 8.0),
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            ),

            // Header Title and Close
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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

            AppSpacing.gapH8,

            // 9:16 Scrollable Cards Grid (2 cards per row)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16.0, 4.0, 16.0, 20.0),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 9 / 16,
                  crossAxisSpacing: 12.0,
                  mainAxisSpacing: 12.0,
                ),
                itemCount: AppColors.noteColorPresets.length,
                itemBuilder: (context, index) {
                  final preset = AppColors.noteColorPresets[index];
                  final isSelected = selectedColorIndex == preset.id;
                  final solidColor = preset.id == 0
                      ? colorScheme.surfaceContainerHighest
                      : preset.resolve(brightness);

                  return Card(
                    elevation: isSelected ? 4 : 0,
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                      side: BorderSide(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.outlineVariant.withValues(alpha: 0.35),
                        width: isSelected ? 2.5 : 1.0,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        AppHaptics.selectionClick();
                        onColorSelected(preset.id);
                        Navigator.pop(context);
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // 1. Background Visual: Image with Dimming or Solid Color
                          if (preset.isImageTheme) ...[
                            Image.asset(
                              preset.imageAsset!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: solidColor,
                                child: const Center(
                                  child: Icon(Icons.broken_image_outlined, size: 32),
                                ),
                              ),
                            ),
                            Container(
                              color: preset.scrimColor.withValues(alpha: preset.scrimOpacity),
                            ),
                          ] else ...[
                            Container(
                              color: solidColor,
                              child: preset.id == 0
                                  ? Center(
                                      child: Icon(
                                        Icons.format_color_reset_outlined,
                                        size: 32,
                                        color: colorScheme.outline,
                                      ),
                                    )
                                  : null,
                            ),
                          ],

                          // 2. Selection Badge (Top Right)
                          if (isSelected)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.3),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ),

                          // 3. Name at the bottom of the card
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(8, 20, 8, 12),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: preset.isImageTheme
                                      ? [
                                          Colors.transparent,
                                          Colors.black.withValues(alpha: 0.8),
                                        ]
                                      : [
                                          Colors.transparent,
                                          (preset.id == 0
                                                  ? colorScheme.surfaceContainerHigh
                                                  : solidColor)
                                              .withValues(alpha: 0.95),
                                        ],
                                ),
                              ),
                              child: Text(
                                preset.name,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: preset.isImageTheme
                                      ? Colors.white
                                      : colorScheme.onSurface,
                                  letterSpacing: 0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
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
