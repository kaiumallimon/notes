import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_dimensions.dart';
import '../constants/app_spacing.dart';

/// Action model for [IOS26AppBar] circular floating frosted-glass buttons.
class IOS26AppBarAction {
  final IconData? icon;
  final Widget? customWidget;
  final VoidCallback onPressed;
  final String? tooltip;
  final int? badgeCount;
  final bool isDestructive;
  final Color? color;

  const IOS26AppBarAction({
    this.icon,
    this.customWidget,
    required this.onPressed,
    this.tooltip,
    this.badgeCount,
    this.isDestructive = false,
    this.color,
  });
}

enum _IOS26AppBarSlot {
  leading,
  title,
  actions,
}

class _IOS26AppBarDelegate extends MultiChildLayoutDelegate {
  final bool shouldCenter;
  final double spacing;

  _IOS26AppBarDelegate({
    required this.shouldCenter,
    this.spacing = 10.0,
  });

  @override
  void performLayout(Size size) {
    double leadingWidth = 0.0;
    if (hasChild(_IOS26AppBarSlot.leading)) {
      final leadingConstraints = BoxConstraints(
        maxWidth: math.max(0.0, size.width / 3),
        maxHeight: size.height,
      );
      final leadingSize = layoutChild(_IOS26AppBarSlot.leading, leadingConstraints);
      leadingWidth = leadingSize.width;
      positionChild(
        _IOS26AppBarSlot.leading,
        Offset(0, (size.height - leadingSize.height) / 2),
      );
    }

    double actionsWidth = 0.0;
    if (hasChild(_IOS26AppBarSlot.actions)) {
      final actionsConstraints = BoxConstraints.loose(size);
      final actionsSize = layoutChild(_IOS26AppBarSlot.actions, actionsConstraints);
      actionsWidth = actionsSize.width;
      positionChild(
        _IOS26AppBarSlot.actions,
        Offset(size.width - actionsWidth, (size.height - actionsSize.height) / 2),
      );
    }

    if (hasChild(_IOS26AppBarSlot.title)) {
      final double leftBound = leadingWidth > 0 ? leadingWidth + spacing : 0.0;
      final double rightBound = actionsWidth > 0 ? size.width - actionsWidth - spacing : size.width;
      final double maxTitleWidth = math.max(0.0, rightBound - leftBound);

      final titleSize = layoutChild(
        _IOS26AppBarSlot.title,
        BoxConstraints.loose(size).copyWith(maxWidth: maxTitleWidth),
      );

      double titleX;
      if (shouldCenter) {
        // Horizontally center the title relative to the overall app bar
        final double screenCenterX = (size.width - titleSize.width) / 2;
        // Clamp so title never overlaps leading on left or actions on right
        titleX = screenCenterX.clamp(
          leftBound,
          math.max(leftBound, rightBound - titleSize.width),
        );
      } else {
        titleX = leftBound;
      }

      final double titleY = (size.height - titleSize.height) / 2;
      positionChild(_IOS26AppBarSlot.title, Offset(titleX, titleY));
    }
  }

  @override
  bool shouldRelayout(_IOS26AppBarDelegate oldDelegate) {
    return oldDelegate.shouldCenter != shouldCenter ||
        oldDelegate.spacing != spacing;
  }
}

/// An iOS 26/27-inspired custom App Bar featuring:
/// - Floating circular frosted-glass buttons with 20px Gaussian blur
/// - Subtle specular white/dark borders and soft elevation shadows
/// - Ambient top-to-bottom background gradient fade
/// - Non-overlapping centered title layout via CustomMultiChildLayout
/// - Editorial typography with Google Fonts Young Serif / Inter
class IOS26AppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<IOS26AppBarAction> actions;
  final VoidCallback? onBack;
  final bool showBack;
  final bool? centerTitle;
  final Color? backgroundColor;
  final TextStyle? titleStyle;
  final int maxActions;

  const IOS26AppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions = const [],
    this.onBack,
    this.showBack = false,
    this.centerTitle,
    this.backgroundColor,
    this.titleStyle,
    this.maxActions = 4,
  });

  @override
  Size get preferredSize => const Size.fromHeight(54.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bg = backgroundColor ?? colorScheme.surface;
    final shouldCenter = centerTitle ?? (showBack || leading != null);

    final Widget? effectiveLeading = showBack
        ? _buildBackButton(context, colorScheme, isDark)
        : leading;

    final displayActions = actions.take(maxActions).toList();

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            bg,
            bg.withValues(alpha: 0.90),
            bg.withValues(alpha: 0.50),
            bg.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 0.80, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4, vertical: AppSpacing.space1),
          child: SizedBox(
            height: 46,
            child: CustomMultiChildLayout(
              delegate: _IOS26AppBarDelegate(
                shouldCenter: shouldCenter,
                spacing: 10.0,
              ),
              children: [
                if (effectiveLeading != null)
                  LayoutId(
                    id: _IOS26AppBarSlot.leading,
                    child: effectiveLeading,
                  ),
                LayoutId(
                  id: _IOS26AppBarSlot.title,
                  child: _buildTitle(context, colorScheme, isDark, shouldCenter),
                ),
                if (displayActions.isNotEmpty)
                  LayoutId(
                    id: _IOS26AppBarSlot.actions,
                    child: _buildActions(context, displayActions, colorScheme, isDark),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(
    BuildContext context,
    ColorScheme colorScheme,
    bool isDark,
    bool shouldCenter,
  ) {
    if (titleWidget != null) {
      return titleWidget!;
    }

    final defaultStyle = GoogleFonts.youngSerif(
      fontSize: shouldCenter ? 20 : 21,
      fontWeight: FontWeight.w400,
      color: colorScheme.onSurface,
      letterSpacing: -0.3,
    );

    return Text(
      title ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: shouldCenter ? TextAlign.center : TextAlign.start,
      style: titleStyle ?? defaultStyle,
    );
  }

  Widget _buildBackButton(BuildContext context, ColorScheme colorScheme, bool isDark) {
    return InkWell(
      onTap: onBack ?? () => Navigator.of(context).maybePop(),
      borderRadius: BorderRadius.circular(100),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(100),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF2C2C2E).withValues(alpha: 0.80)
                  : Colors.white.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.22)
                    : Colors.white.withValues(alpha: 0.95),
                width: 0.9,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                LucideIcons.chevronLeft,
                size: AppDimensions.iconSmall,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    List<IOS26AppBarAction> displayActions,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (int i = 0; i < displayActions.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          _buildActionButton(context, displayActions[i], colorScheme, isDark),
        ],
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    IOS26AppBarAction action,
    ColorScheme colorScheme,
    bool isDark,
  ) {
    return Tooltip(
      message: action.tooltip ?? '',
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          InkWell(
            onTap: action.onPressed,
            borderRadius: BorderRadius.circular(100),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF2C2C2E).withValues(alpha: 0.80)
                        : Colors.white.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.22)
                          : Colors.white.withValues(alpha: 0.95),
                      width: 0.9,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: action.customWidget ??
                        Icon(
                          action.icon,
                          size: AppDimensions.iconSmall,
                          color: action.color ??
                              (action.isDestructive
                                  ? const Color(0xFFFF453A)
                                  : colorScheme.onSurface),
                        ),
                  ),
                ),
              ),
            ),
          ),
          if (action.badgeCount != null && action.badgeCount! > 0)
            Positioned(
              top: -2,
              right: -3,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? colorScheme.surface : Colors.white,
                      width: 1,
                    ),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 14,
                    minHeight: 14,
                  ),
                  child: Text(
                    action.badgeCount! > 99 ? '99+' : '${action.badgeCount}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
