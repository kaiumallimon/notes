import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../domain/entities/folder_entity.dart';

class AddEditFolderDialog extends StatefulWidget {
  final FolderEntity? folder;

  const AddEditFolderDialog({super.key, this.folder});

  static Future<Map<String, dynamic>?> show(
    BuildContext context, {
    FolderEntity? folder,
  }) {
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => AddEditFolderDialog(folder: folder),
    );
  }

  @override
  State<AddEditFolderDialog> createState() => _AddEditFolderDialogState();
}

class _AddEditFolderDialogState extends State<AddEditFolderDialog> {
  late final TextEditingController _controller;
  late int _selectedColorIndex;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.folder?.name ?? '');
    _selectedColorIndex = widget.folder?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop({
      'name': name,
      'colorIndex': _selectedColorIndex,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEditing = widget.folder != null;

    return AlertDialog(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusDialog),
      title: Text(
        isEditing ? AppStrings.actionEditFolder : AppStrings.actionAddFolder,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: AppStrings.folderNameHint,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest,
                  border: const OutlineInputBorder(
                    borderRadius: AppRadius.radiusMd,
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
              AppSpacing.gapH16,
              // Color picker row for folders
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: List.generate(
                  AppColors.folderColorPresets.length,
                  (index) {
                    final preset = AppColors.folderColorPresets[index];
                    final isSelected = _selectedColorIndex == index;
                    final color = index == 0
                        ? colorScheme.primary
                        : preset.resolve(theme.brightness);

                    return GestureDetector(
                      onTap: () {
                        AppHaptics.selectionClick();
                        setState(() => _selectedColorIndex = index);
                      },
                      child: Container(
                        width: AppDimensions.colorPickerItemSize,
                        height: AppDimensions.colorPickerItemSize,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: colorScheme.onSurface, width: 2.5)
                              : Border.all(
                                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                                  width: 1.0,
                                ),
                        ),
                        child: isSelected
                            ? Center(
                                child: Icon(
                                  Icons.check_rounded,
                                  size: AppDimensions.iconSmall,
                                  color: index == 0 ? colorScheme.onPrimary : colorScheme.onSurface,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: AppSpacing.paddingCard,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.actionCancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? AppStrings.actionSave : AppStrings.actionConfirm),
        ),
      ],
    );
  }
}
