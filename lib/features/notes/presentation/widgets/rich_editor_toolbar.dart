import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/utils/app_haptics.dart';
import 'rich_content_controller.dart';

/// Floating/pinned Material 3 bottom toolbar for rich content formatting
/// in the note editor body (H1, H2, H3, Bold, Italic, Underline, Strikethrough,
/// Highlight, Alignments, Quotes, Lists, Links, Images).
class RichEditorToolbar extends StatelessWidget {
  final RichContentController controller;
  final TextAlign currentAlignment;
  final ValueChanged<TextAlign> onAlignmentChanged;
  final VoidCallback onInsertLink;
  final VoidCallback onInsertImage;
  final bool isImageTheme;

  const RichEditorToolbar({
    super.key,
    required this.controller,
    required this.currentAlignment,
    required this.onAlignmentChanged,
    required this.onInsertLink,
    required this.onInsertImage,
    this.isImageTheme = false,
  });

  Widget _buildButton({
    required BuildContext context,
    required Widget child,
    required String tooltip,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final activeBg = isImageTheme
        ? Colors.white.withValues(alpha: 0.25)
        : colorScheme.primaryContainer;
    final activeFg = isImageTheme
        ? Colors.white
        : colorScheme.onPrimaryContainer;
    final inactiveFg = isImageTheme
        ? Colors.white.withValues(alpha: 0.85)
        : colorScheme.onSurfaceVariant;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isActive ? activeBg : Colors.transparent,
        borderRadius: AppRadius.radiusSm,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            AppHaptics.selectionClick();
            onTap();
          },
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            child: DefaultTextStyle(
              style: theme.textTheme.labelMedium!.copyWith(
                fontWeight: FontWeight.bold,
                color: isActive ? activeFg : inactiveFg,
              ),
              child: IconTheme(
                data: IconThemeData(
                  size: 20,
                  color: isActive ? activeFg : inactiveFg,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider(ColorScheme colorScheme) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.space2),
      color: isImageTheme
          ? Colors.white.withValues(alpha: 0.2)
          : colorScheme.outlineVariant.withValues(alpha: 0.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bgColor = isImageTheme
        ? Colors.black.withValues(alpha: 0.88)
        : colorScheme.surfaceContainerHigh;
    final borderColor = isImageTheme
        ? Colors.white.withValues(alpha: 0.15)
        : colorScheme.outlineVariant.withValues(alpha: 0.35);

    return Container(
      height: 48.0,
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(color: borderColor, width: AppDimensions.strokeThin),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 6,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        child: Row(
          children: [
            // Headings
            _buildButton(
              context: context,
              child: const Text('H1'),
              tooltip: 'Heading 1',
              isActive: controller.isHeading(1),
              onTap: () => controller.toggleHeading(1),
            ),
            _buildButton(
              context: context,
              child: const Text('H2'),
              tooltip: 'Heading 2',
              isActive: controller.isHeading(2),
              onTap: () => controller.toggleHeading(2),
            ),
            _buildButton(
              context: context,
              child: const Text('H3'),
              tooltip: 'Heading 3',
              isActive: controller.isHeading(3),
              onTap: () => controller.toggleHeading(3),
            ),

            _buildDivider(colorScheme),

            // Inline styles
            _buildButton(
              context: context,
              child: const Icon(Icons.format_bold_rounded),
              tooltip: 'Bold',
              isActive: controller.isBold,
              onTap: controller.toggleBold,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_italic_rounded),
              tooltip: 'Italic',
              isActive: controller.isItalic,
              onTap: controller.toggleItalic,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_underlined_rounded),
              tooltip: 'Underline',
              isActive: controller.isUnderline,
              onTap: controller.toggleUnderline,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_strikethrough_rounded),
              tooltip: 'Strikethrough',
              isActive: controller.isStrikethrough,
              onTap: controller.toggleStrikethrough,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.border_color_rounded),
              tooltip: 'Highlight',
              isActive: controller.isHighlight,
              onTap: controller.toggleHighlight,
            ),

            _buildDivider(colorScheme),

            // Alignments
            _buildButton(
              context: context,
              child: const Icon(Icons.format_align_left_rounded),
              tooltip: 'Align Left',
              isActive: currentAlignment == TextAlign.left || currentAlignment == TextAlign.start,
              onTap: () => onAlignmentChanged(TextAlign.left),
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_align_center_rounded),
              tooltip: 'Align Center',
              isActive: currentAlignment == TextAlign.center,
              onTap: () => onAlignmentChanged(TextAlign.center),
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_align_right_rounded),
              tooltip: 'Align Right',
              isActive: currentAlignment == TextAlign.right,
              onTap: () => onAlignmentChanged(TextAlign.right),
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_align_justify_rounded),
              tooltip: 'Justify',
              isActive: currentAlignment == TextAlign.justify,
              onTap: () => onAlignmentChanged(TextAlign.justify),
            ),

            _buildDivider(colorScheme),

            // Blocks & Lists
            _buildButton(
              context: context,
              child: const Icon(Icons.format_quote_rounded),
              tooltip: 'Quote',
              isActive: controller.isQuote,
              onTap: controller.toggleQuote,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_list_bulleted_rounded),
              tooltip: 'Bullet List',
              isActive: controller.isBulletList,
              onTap: controller.toggleBulletList,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.format_list_numbered_rounded),
              tooltip: 'Numbered List',
              isActive: controller.isNumberedList,
              onTap: controller.toggleNumberedList,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.checklist_rounded),
              tooltip: 'Checklist',
              isActive: controller.isChecklist,
              onTap: controller.toggleChecklist,
            ),

            _buildDivider(colorScheme),

            // Inserts
            _buildButton(
              context: context,
              child: const Icon(Icons.link_rounded),
              tooltip: controller.hasLink ? 'Edit Link' : 'Insert Link',
              isActive: controller.hasLink,
              onTap: onInsertLink,
            ),
            _buildButton(
              context: context,
              child: const Icon(Icons.image_outlined),
              tooltip: 'Add Images from Gallery',
              isActive: false,
              onTap: onInsertImage,
            ),
          ],
        ),
      ),
    );
  }
}
