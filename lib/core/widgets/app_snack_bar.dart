import 'dart:async';
import 'package:flutter/material.dart';

import '../constants/app_dimensions.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';

/// Top-anchored Material 3 In-App SnackBar / Banner.
/// Features theme-dependent tonal container, smooth top entrance/exit transitions,
/// optional action buttons (e.g. Undo), swipe-to-dismiss, and 3-second auto-dismissal.
class AppSnackBar {
  static _ActiveSnackBar? _activeSnackBar;

  /// Shows a top-anchored Material 3 snackbar.
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Dismiss any previously showing snackbar
    _activeSnackBar?.dismiss();

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    late final OverlayEntry entry;
    final stateKey = GlobalKey<_TopSnackBarWidgetState>();

    entry = OverlayEntry(
      builder: (context) => _TopSnackBarWidget(
        key: stateKey,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        icon: icon,
        duration: duration,
        onDismissed: () {
          entry.remove();
          if (_activeSnackBar?.entry == entry) {
            _activeSnackBar = null;
          }
        },
      ),
    );

    _activeSnackBar = _ActiveSnackBar(
      entry: entry,
      dismiss: () => stateKey.currentState?.dismiss(),
    );

    overlay.insert(entry);
  }

  /// Manually dismisses any active top snackbar.
  static void hide() {
    _activeSnackBar?.dismiss();
  }
}

class _ActiveSnackBar {
  final OverlayEntry entry;
  final VoidCallback dismiss;

  _ActiveSnackBar({required this.entry, required this.dismiss});
}

class _TopSnackBarWidget extends StatefulWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;
  final Duration duration;
  final VoidCallback onDismissed;

  const _TopSnackBarWidget({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_TopSnackBarWidget> createState() => _TopSnackBarWidgetState();
}

class _TopSnackBarWidgetState extends State<_TopSnackBarWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offsetAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _dismissTimer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
    );

    _controller.forward();

    // Auto-dismiss after the specified duration (default 3 seconds)
    _dismissTimer = Timer(widget.duration, () {
      dismiss();
    });
  }

  void dismiss() {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    _dismissTimer?.cancel();
    _controller.reverse().then((_) {
      if (mounted) {
        widget.onDismissed();
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: topPadding + AppSpacing.space2,
      left: AppSpacing.space4,
      right: AppSpacing.space4,
      child: SlideTransition(
        position: _offsetAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.primaryDelta != null && details.primaryDelta! < -4) {
                dismiss();
              }
            },
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 560.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: AppRadius.radiusFull,
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                      width: AppDimensions.strokeThin,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 16.0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          size: AppDimensions.iconSmall,
                          color: colorScheme.primary,
                        ),
                        AppSpacing.gapW12,
                      ],
                      Flexible(
                        child: Text(
                          widget.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.actionLabel != null && widget.onAction != null) ...[
                        AppSpacing.gapW8,
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                            foregroundColor: colorScheme.primary,
                          ),
                          onPressed: () {
                            dismiss();
                            widget.onAction?.call();
                          },
                          child: Text(
                            widget.actionLabel!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
