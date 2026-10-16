import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../domain/entities/folder_entity.dart';

class AddEditFolderBottomSheet extends StatefulWidget {
  final FolderEntity? folder;

  const AddEditFolderBottomSheet({super.key, this.folder});

  static Future<Map<String, dynamic>?> show(
    BuildContext context, {
    FolderEntity? folder,
  }) {
    AppHaptics.lightImpact();
    return showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditFolderBottomSheet(folder: folder),
    );
  }

  @override
  State<AddEditFolderBottomSheet> createState() => _AddEditFolderBottomSheetState();
}

class _AddEditFolderBottomSheetState extends State<AddEditFolderBottomSheet> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.folder?.name ?? '');
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    AppHaptics.selectionClick();
    Navigator.of(context).pop({
      'name': name,
      'colorIndex': widget.folder?.colorIndex ?? 0,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewInsets = MediaQuery.of(context).viewInsets;
    final isEditing = widget.folder != null;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.extraLarge),
        ),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.space4,
        right: AppSpacing.space4,
        top: AppSpacing.space3,
        bottom: AppSpacing.space4 + viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top drag handle
            Center(
              child: Container(
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AppSpacing.gapH16,

            // Header title & close button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEditing ? AppStrings.actionEditFolder : AppStrings.actionAddFolder,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: AppStrings.actionClose,
                  onPressed: () => Navigator.of(context).pop(),
                  visualDensity: VisualDensity.compact,
                  color: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            AppSpacing.gapH16,

            // Input field: borderless textfield with left icon
            Container(
              height: 52.0,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: AppRadius.radiusFull,
              ),
              padding: const EdgeInsets.only(left: 16.0, right: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    isEditing ? Icons.folder_rounded : Icons.create_new_folder_rounded,
                    size: AppDimensions.iconStandard,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: AppStrings.folderNameHint,
                        hintStyle: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.outline,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
            ),
            AppSpacing.gapH24,

            // Action buttons row: Cancel & Confirm / Save
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(AppStrings.actionCancel),
                ),
                AppSpacing.gapW8,
                FilledButton(
                  onPressed: _submit,
                  child: Text(isEditing ? AppStrings.actionSave : AppStrings.actionConfirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Backwards compatibility alias for callers/tests that might reference AddEditFolderDialog
typedef AddEditFolderDialog = AddEditFolderBottomSheet;
