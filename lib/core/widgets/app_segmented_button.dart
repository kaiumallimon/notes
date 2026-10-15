import 'package:flutter/material.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_motion.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';

/// A Material 3 segmented button control with:
/// - Zero borders
/// - XS gaps (4dp) between items
/// - Slightly filled unselected background with primary selected fill
/// - First item left-pill and last item right-pill
/// - Any selected item dynamically animates into a complete full pill (left + right)
class AppSegmentedButton<T> extends StatelessWidget {
  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;

  const AppSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
  });

  BorderRadius _getBorderRadius(int index, bool isSelected) {
    // If selected, morph into a complete full pill (left + right)
    if (isSelected) {
      return AppRadius.radiusFull;
    }

    final isFirst = index == 0;
    final isLast = index == segments.length - 1;

    if (isFirst) {
      // First item: left side pill, right side subtle xs radius
      return const BorderRadius.only(
        topLeft: Radius.circular(AppRadius.full),
        bottomLeft: Radius.circular(AppRadius.full),
        topRight: Radius.circular(AppRadius.extraSmall),
        bottomRight: Radius.circular(AppRadius.extraSmall),
      );
    } else if (isLast) {
      // Last item: right side pill, left side subtle xs radius
      return const BorderRadius.only(
        topRight: Radius.circular(AppRadius.full),
        bottomRight: Radius.circular(AppRadius.full),
        topLeft: Radius.circular(AppRadius.extraSmall),
        bottomLeft: Radius.circular(AppRadius.extraSmall),
      );
    }

    // Middle items: subtle xs radius
    return AppRadius.radiusXs;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        for (int i = 0; i < segments.length; i++) ...[
          if (i > 0) AppSpacing.gapW4, // xs gap (4dp)
          Expanded(
            child: _buildSegmentItem(
              context: context,
              theme: theme,
              colorScheme: colorScheme,
              segment: segments[i],
              index: i,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSegmentItem({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required ButtonSegment<T> segment,
    required int index,
  }) {
    final isSelected = selected.contains(segment.value);
    final borderRadius = _getBorderRadius(index, isSelected);

    final backgroundColor = isSelected
        ? colorScheme.primary
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5);

    final foregroundColor = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return AnimatedContainer(
      duration: AppMotion.shortTransition,
      curve: AppMotion.emphasized,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: segment.enabled
              ? () => onSelectionChanged({segment.value})
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.space3,
              horizontal: AppSpacing.space2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (segment.icon != null) ...[
                  IconTheme(
                    data: IconThemeData(
                      color: foregroundColor,
                      size: AppDimensions.iconSmall,
                    ),
                    child: segment.icon!,
                  ),
                  AppSpacing.gapW8,
                ],
                if (segment.label != null)
                  Flexible(
                    child: DefaultTextStyle(
                      style: theme.textTheme.labelMedium!.copyWith(
                        color: foregroundColor,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      child: segment.label!,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
