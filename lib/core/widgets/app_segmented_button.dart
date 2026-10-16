import 'package:flutter/material.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_motion.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../theme/motion_physics.dart';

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
  final double height;
  final bool isScrollable;
  final bool emptySelectionAllowed;

  const AppSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelectionChanged,
    this.height = AppDimensions.minTouchTarget,
    this.isScrollable = false,
    this.emptySelectionAllowed = false,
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

  double _computeSegmentWidth(BuildContext context, ButtonSegment<T> segment) {
    final theme = Theme.of(context);
    final textStyle = (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w600,
    );
    double width = AppSpacing.space6; // 24 horizontal padding (12 left + 12 right)
    if (segment.icon != null) {
      width += AppDimensions.iconSmall + AppSpacing.space2; // 18 + 8 = 26
    }
    if (segment.label is Text) {
      final text = (segment.label as Text).data ?? '';
      final painter = TextPainter(
        text: TextSpan(text: text, style: textStyle),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout();
      width += painter.width;
    } else if (segment.label != null) {
      width += 60.0;
    }
    return width.clamp(72.0, 240.0);
  }

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final count = segments.length;
    final selectedIndex = segments.indexWhere((s) => selected.contains(s.value));
    final hasSelection = selectedIndex >= 0;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.maxWidth;
          const gap = AppSpacing.space1; // 4dp xs gap

          List<double> widths;
          double contentWidth;

          if (!isScrollable) {
            final segmentWidth = (totalWidth - (count - 1) * gap) / count;
            widths = List<double>.filled(count, segmentWidth);
            contentWidth = totalWidth;
          } else {
            widths = segments.map((s) => _computeSegmentWidth(context, s)).toList();
            final totalNeededWidth = widths.fold<double>(0.0, (sum, w) => sum + w) + (count - 1) * gap;

            if (totalNeededWidth <= totalWidth) {
              final extra = (totalWidth - totalNeededWidth) / count;
              for (int i = 0; i < count; i++) {
                widths[i] += extra;
              }
              contentWidth = totalWidth;
            } else {
              contentWidth = totalNeededWidth;
            }
          }

          final offsets = <double>[];
          double currentOffset = 0.0;
          for (int i = 0; i < count; i++) {
            offsets.add(currentOffset);
            currentOffset += widths[i] + gap;
          }

          final indicatorLeft = hasSelection ? offsets[selectedIndex] : 0.0;
          final indicatorWidth = hasSelection ? widths[selectedIndex] : 0.0;

          final content = SizedBox(
            width: contentWidth,
            height: height,
            child: Stack(
              children: [
                // Layer 0: Unselected Background Tracks with XS Gaps
                Row(
                  children: [
                    for (int i = 0; i < count; i++) ...[
                      if (i > 0) AppSpacing.gapW4,
                      SizedBox(
                        width: widths[i],
                        height: height,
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
                    width: indicatorWidth,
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
                      SizedBox(
                        width: widths[i],
                        height: height,
                        child: _SegmentInteractiveItem<T>(
                          segment: segments[i],
                          isSelected: selected.contains(segments[i].value),
                          borderRadius: selected.contains(segments[i].value)
                              ? AppRadius.radiusFull
                              : getUnselectedRadius(i, count),
                          onTap: segments[i].enabled
                              ? () {
                                  if (emptySelectionAllowed && selected.contains(segments[i].value)) {
                                    onSelectionChanged({});
                                  } else {
                                    onSelectionChanged({segments[i].value});
                                  }
                                }
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );

          if (isScrollable && contentWidth > totalWidth) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const SmoothMaterialScrollPhysics(),
              child: content,
            );
          }

          return content;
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
