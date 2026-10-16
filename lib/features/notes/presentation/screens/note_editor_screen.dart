import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/note_entity.dart';
import '../providers/note_editor_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/color_picker_bottom_sheet.dart';
import '../widgets/confirmation_dialog.dart';
import '../../../folders/presentation/providers/folders_provider.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteEntity? initialNote;

  const NoteEditorScreen({super.key, this.initialNote});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final NoteEditorProvider _editorProvider;
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _tagInputController;

  @override
  void initState() {
    super.initState();
    _editorProvider = sl<NoteEditorProvider>()..init(widget.initialNote);
    _titleController = TextEditingController(text: _editorProvider.title);
    _contentController = TextEditingController(text: _editorProvider.content);
    _tagInputController = TextEditingController();

    _titleController.addListener(() {
      _editorProvider.setTitle(_titleController.text);
    });
    _contentController.addListener(() {
      _editorProvider.setContent(_contentController.text);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagInputController.dispose();
    _editorProvider.dispose();
    super.dispose();
  }

  Future<void> _handleSaveAndExit() async {
    if (_editorProvider.canSave && _editorProvider.hasModified) {
      final savedNote = await _editorProvider.save();
      if (savedNote != null && mounted) {
        context.read<NotesProvider>().loadNotes();
      }
    }
    if (mounted) {
      context.pop();
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: AppStrings.dialogDeleteTitle,
      message: AppStrings.dialogDeleteMessage,
      confirmLabel: AppStrings.actionDelete,
      isDestructive: true,
    );

    if (confirmed && mounted) {
      if (!_editorProvider.isNew) {
        await context.read<NotesProvider>().deleteNote(_editorProvider.id);
      }
      if (mounted) {
        context.pop();
      }
    }
  }

  void _handleAddTag() {
    final text = _tagInputController.text.trim();
    if (text.isNotEmpty) {
      _editorProvider.addTag(text);
      _tagInputController.clear();
    }
  }

  void _showFolderPicker(BuildContext context, NoteEditorProvider editor) {
    final foldersProvider = context.read<FoldersProvider>();
    final folders = foldersProvider.folders;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.radiusBottomSheet,
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSpacing.gapH12,
              Text(
                AppStrings.titleFolders,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              AppSpacing.gapH8,
              ListTile(
                leading: const Icon(LucideIcons.folderX),
                title: const Text('None (Unassigned)'),
                trailing: editor.folderId == null ? const Icon(LucideIcons.check) : null,
                onTap: () {
                  editor.setFolderId(null);
                  Navigator.pop(sheetContext);
                },
              ),
              for (final folder in folders)
                ListTile(
                  leading: const Icon(LucideIcons.folder),
                  title: Text(folder.name),
                  trailing: editor.folderId == folder.id ? const Icon(LucideIcons.check) : null,
                  onTap: () {
                    editor.setFolderId(folder.id);
                    Navigator.pop(sheetContext);
                  },
                ),
              AppSpacing.gapH16,
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _editorProvider,
      child: Consumer<NoteEditorProvider>(
        builder: (context, editor, _) {
          final theme = Theme.of(context);
          final colorScheme = theme.colorScheme;
          final brightness = theme.brightness;

          final colorPreset = AppColors.noteColorPresets[
              editor.colorIndex.clamp(0, AppColors.noteColorPresets.length - 1)];
          final backgroundColor = colorPreset.id == 0
              ? colorScheme.surface
              : colorPreset.resolve(brightness);

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              await _handleSaveAndExit();
            },
            child: Scaffold(
              backgroundColor: backgroundColor,
              appBar: AppBar(
                backgroundColor: backgroundColor,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(LucideIcons.arrowLeft, size: AppDimensions.iconStandard),
                  tooltip: AppStrings.tooltipBack,
                  onPressed: _handleSaveAndExit,
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      LucideIcons.folder,
                      size: AppDimensions.iconStandard,
                      color: editor.folderId != null ? colorScheme.primary : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: AppStrings.titleFolders,
                    onPressed: () => _showFolderPicker(context, editor),
                  ),
                  IconButton(
                    icon: Icon(
                      LucideIcons.pin,
                      size: AppDimensions.iconStandard,
                      color: editor.isPinned ? colorScheme.primary : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: AppStrings.tooltipPin,
                    onPressed: editor.togglePin,
                  ),
                  IconButton(
                    icon: Icon(
                      LucideIcons.archive,
                      size: AppDimensions.iconStandard,
                      color: editor.isArchived ? colorScheme.primary : colorScheme.onSurfaceVariant,
                    ),
                    tooltip: AppStrings.tooltipArchive,
                    onPressed: editor.toggleArchive,
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.palette, size: AppDimensions.iconStandard),
                    tooltip: AppStrings.tooltipColorPicker,
                    onPressed: () => ColorPickerBottomSheet.show(
                      context: context,
                      selectedColorIndex: editor.colorIndex,
                      onColorSelected: editor.setColorIndex,
                    ),
                  ),
                  if (!editor.isNew)
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: AppDimensions.iconStandard),
                      tooltip: AppStrings.tooltipDelete,
                      onPressed: _handleDelete,
                    ),
                  AppSpacing.gapW8,
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: AppSpacing.paddingEditor,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title input
                            TextField(
                              controller: _titleController,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText: AppStrings.noteTitleHint,
                                hintStyle: theme.textTheme.headlineSmall?.copyWith(
                                  color: colorScheme.outline,
                                  fontWeight: FontWeight.bold,
                                ),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              maxLines: null,
                              textCapitalization: TextCapitalization.sentences,
                            ),

                            AppSpacing.gapH16,

                            // Content input
                            TextField(
                              controller: _contentController,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface,
                                height: 1.5,
                              ),
                              decoration: InputDecoration(
                                hintText: AppStrings.noteContentHint,
                                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.outline,
                                  height: 1.5,
                                ),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                              maxLines: null,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom tags & timestamp footer
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space4,
                        vertical: AppSpacing.space2,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                            width: AppDimensions.strokeThin,
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tag chips
                          if (editor.tags.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.space2),
                              child: Wrap(
                                spacing: AppSpacing.space2,
                                runSpacing: AppSpacing.space1,
                                children: editor.tags.map((tag) {
                                  return InputChip(
                                    label: Text('#$tag'),
                                    onDeleted: () => editor.removeTag(tag),
                                    deleteIcon: const Icon(
                                      LucideIcons.x,
                                      size: AppDimensions.iconSmall,
                                    ),
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: AppRadius.radiusFull,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),

                          // Add tag row & timestamp
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: AppDimensions.standardChipHeight + AppSpacing.space2,
                                  child: TextField(
                                    controller: _tagInputController,
                                    decoration: InputDecoration(
                                      hintText: AppStrings.addTagHint,
                                      filled: true,
                                      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.space3,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: const Icon(
                                          LucideIcons.plus,
                                          size: AppDimensions.iconSmall,
                                        ),
                                        onPressed: _handleAddTag,
                                        padding: EdgeInsets.zero,
                                      ),
                                      border: const OutlineInputBorder(
                                        borderRadius: AppRadius.radiusFull,
                                        borderSide: BorderSide.none,
                                      ),
                                    ),
                                    onSubmitted: (_) => _handleAddTag(),
                                    style: theme.textTheme.labelMedium,
                                  ),
                                ),
                              ),
                              AppSpacing.gapW16,
                              Text(
                                '${AppStrings.editedPrefix}${DateFormatter.formatNoteDate(editor.updatedAt)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
