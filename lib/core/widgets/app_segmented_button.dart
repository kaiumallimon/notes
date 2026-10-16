import 'package:flutter/material.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_motion.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';

/// A Material 3 segmented button control following stock Android M3 physics:
/// - Zero borders
/// - Visible XS gaps (4dp) between items
/// - Slightly filled unselected segments with primary selected fill
/// - First item left-pill and last item right-pill
/// - Selected indicator is a complete full pill (left + right)
/// - Stock M3 sliding pill motion with Curves.easeInOutCubicEmphasized and 300ms duration
/// - Clean fluid pill-clipped ripples without geometric distortion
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

  static BorderRadius getUnselectedRadius(int index, int total) {
    if (total <= 1) return AppRadius.radiusFull;
    if (index == 0) {
      return const BorderRadius.only(
        topLeft: Radius.circular(AppRadius.full),
        bottomLeft: Radius.circular(AppRadius.full),
        topRight: Radius.circular(AppRadius.extraSmall),
        bottomRight: Radius.circular(AppRadius.extraSmall),
      );
    } else if (index == total - 1) {
      return const BorderRadius.only(
        topRight: Radius.circular(AppRadius.full),
        bottomRight: Radius.circular(AppRadius.full),
        topLeft: Radius.circular(AppRadius.extraSmall),
        bottomLeft: Radius.circular(AppRadius.extraSmall),
      );
    }
    return AppRadius.radiusXs;
  }

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedIndex = segments.indexWhere((s) => selected.contains(s.value));
    final hasSelection = selectedIndex >= 0;

    return SizedBox(
      height: AppDimensions.minTouchTarget,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          const gap = AppSpacing.space1; // 4dp xs gap
          final count = segments.length;
          final segmentWidth = (totalWidth - (count - 1) * gap) / count;
          final indicatorLeft = hasSelection ? selectedIndex * (segmentWidth + gap) : 0.0;

          return Stack(
            children: [
              // Layer 0: Unselected Background Tracks with XS Gaps
              Row(
                children: [
                  for (int i = 0; i < count; i++) ...[
                    if (i > 0) AppSpacing.gapW4,
                    Expanded(
                      child: AnimatedOpacity(
                        opacity: selected.contains(segments[i].value) ? 0.0 : 1.0,
                        duration: AppMotion.shortTransition,
                        curve: AppMotion.emphasized,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                            borderRadius: getUnselectedRadius(i, count),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              // Layer 1: Stock M3 Sliding Pill Indicator (Full Pill)
              if (hasSelection)
                AnimatedPositioned(
                  left: indicatorLeft,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  duration: AppMotion.standardTransition,
                  curve: AppMotion.emphasized,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: AppRadius.radiusFull,
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.12),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),

              // Layer 2: Interactive Foreground Layer with Pill Ripples
              Row(
                children: [
                  for (int i = 0; i < count; i++) ...[
                    if (i > 0) AppSpacing.gapW4,
                    Expanded(
                      child: _SegmentInteractiveItem<T>(
                        segment: segments[i],
                        isSelected: selected.contains(segments[i].value),
                        borderRadius: selected.contains(segments[i].value)
                            ? AppRadius.radiusFull
                            : getUnselectedRadius(i, count),
                        onTap: segments[i].enabled
                            ? () => onSelectionChanged({segments[i].value})
                            : null,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SegmentInteractiveItem<T> extends StatelessWidget {
  final ButtonSegment<T> segment;
  final bool isSelected;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  const _SegmentInteractiveItem({
    required this.segment,
    required this.isSelected,
    required this.borderRadius,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final targetForegroundColor = !segment.enabled
        ? colorScheme.onSurface.withValues(alpha: 0.38)
        : isSelected
            ? colorScheme.onPrimary
            : colorScheme.onSurfaceVariant;

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: borderRadius,
        splashColor: isSelected
            ? colorScheme.onPrimary.withValues(alpha: 0.16)
            : colorScheme.primary.withValues(alpha: 0.12),
        highlightColor: isSelected
            ? colorScheme.onPrimary.withValues(alpha: 0.08)
            : colorScheme.primary.withValues(alpha: 0.08),
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space2),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: targetForegroundColor),
              duration: AppMotion.shortTransition,
              curve: AppMotion.emphasized,
              builder: (context, color, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (segment.icon != null) ...[
                      IconTheme(
                        data: IconThemeData(
                          color: color,
                          size: AppDimensions.iconSmall,
                        ),
                        child: segment.icon!,
                      ),
                      AppSpacing.gapW8,
                    ],
                    if (segment.label != null)
                      Flexible(
                        child: DefaultTextStyle(
                          style: (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
                            color: color,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          child: segment.label!,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
