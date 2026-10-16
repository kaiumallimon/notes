import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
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

  @override
  void initState() {
    super.initState();
    _editorProvider = sl<NoteEditorProvider>()..init(widget.initialNote);
    _titleController = TextEditingController(text: _editorProvider.title);
    _contentController = TextEditingController(text: _editorProvider.content);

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

  void _showFolderPicker(BuildContext context, NoteEditorProvider editor) {
    final foldersProvider = context.read<FoldersProvider>();
    final folders = foldersProvider.folders;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusBottomSheet),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSpacing.gapH12,
              Text(
                AppStrings.titleFolders,
                style: Theme.of(sheetContext).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.gapH8,
              ListTile(
                leading: const Icon(Icons.folder_off_outlined),
                title: const Text('None (Unassigned)'),
                trailing: editor.folderId == null ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  AppHaptics.selectionClick();
                  editor.setFolderId(null);
                  Navigator.pop(sheetContext);
                },
              ),
              for (final folder in folders)
                ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(folder.name),
                  trailing: editor.folderId == folder.id ? const Icon(Icons.check_rounded) : null,
                  onTap: () {
                    AppHaptics.selectionClick();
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

          final colorPreset = AppColors
              .noteColorPresets[editor.colorIndex.clamp(0, AppColors.noteColorPresets.length - 1)];
          final backgroundColor = colorPreset.id == 0
              ? colorScheme.surface
              : colorPreset.resolve(brightness);
          final textColor = colorPreset.resolveTextColor(theme);
          final secondaryTextColor = colorPreset.resolveSecondaryTextColor(theme);
          final isDarkBackground = colorPreset.isImageTheme
              ? (colorPreset.overrideBrightness == Brightness.dark)
              : (brightness == Brightness.dark);
          final systemOverlayStyle = isDarkBackground
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark;

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              await _handleSaveAndExit();
            },
            child: Scaffold(
              extendBodyBehindAppBar: colorPreset.isImageTheme,
              backgroundColor: colorPreset.isImageTheme ? Colors.black : backgroundColor,
              appBar: AppBar(
                systemOverlayStyle: systemOverlayStyle,
                backgroundColor: colorPreset.isImageTheme ? Colors.transparent : backgroundColor,
                elevation: 0,
                scrolledUnderElevation: 0,
                leading: IconButton(
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    size: AppDimensions.iconStandard,
                    color: textColor,
                  ),
                  tooltip: AppStrings.tooltipBack,
                  onPressed: _handleSaveAndExit,
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      editor.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                      size: AppDimensions.iconStandard,
                      color: editor.isPinned
                          ? (colorPreset.isImageTheme ? textColor : colorScheme.primary)
                          : (colorPreset.isImageTheme ? secondaryTextColor : colorScheme.onSurfaceVariant),
                    ),
                    tooltip: AppStrings.tooltipPin,
                    onPressed: () {
                      AppHaptics.lightImpact();
                      editor.togglePin();
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.palette_outlined,
                      size: AppDimensions.iconStandard,
                      color: textColor,
                    ),
                    tooltip: AppStrings.tooltipColorPicker,
                    onPressed: () {
                      AppHaptics.selectionClick();
                      ColorPickerBottomSheet.show(
                        context: context,
                        selectedColorIndex: editor.colorIndex,
                        onColorSelected: editor.setColorIndex,
                      );
                    },
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: AppDimensions.iconStandard,
                      color: textColor,
                    ),
                    tooltip: AppStrings.tooltipMore,
                    shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
                    clipBehavior: Clip.antiAlias,
                    menuPadding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: AppDimensions.popupMenuMinWidth,
                    ),
                    color: colorScheme.surfaceContainerHigh,
                    elevation: 2,
                    onSelected: (value) {
                      AppHaptics.selectionClick();
                      switch (value) {
                        case 'folder':
                          _showFolderPicker(context, editor);
                          break;
                        case 'archive':
                          editor.toggleArchive();
                          break;
                        case 'delete':
                          _handleDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) {
                      String folderLabel = AppStrings.titleFolders;
                      if (editor.folderId != null) {
                        final foldersProvider = context.read<FoldersProvider>();
                        try {
                          final f = foldersProvider.folders.firstWhere(
                            (x) => x.id == editor.folderId,
                          );
                          folderLabel = '${AppStrings.titleFolders}: ${f.name}';
                        } catch (_) {}
                      }

                      return [
                        PopupMenuItem<String>(
                          value: 'folder',
                          child: Row(
                            children: [
                              Icon(
                                Icons.folder_outlined,
                                size: AppDimensions.iconSmall,
                                color: editor.folderId != null
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              AppSpacing.gapW12,
                              Expanded(
                                child: Text(
                                  folderLabel,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'archive',
                          child: Row(
                            children: [
                              Icon(
                                editor.isArchived
                                    ? Icons.unarchive_outlined
                                    : Icons.archive_outlined,
                                size: AppDimensions.iconSmall,
                                color: editor.isArchived
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              AppSpacing.gapW12,
                              Text(
                                editor.isArchived
                                    ? AppStrings.actionUnarchive
                                    : AppStrings.actionArchive,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!editor.isNew)
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline_rounded,
                                  size: AppDimensions.iconSmall,
                                  color: colorScheme.error,
                                ),
                                AppSpacing.gapW12,
                                Text(
                                  AppStrings.actionDelete,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ];
                    },
                  ),
                  AppSpacing.gapW8,
                ],
              ),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  if (colorPreset.isImageTheme) ...[
                    Positioned.fill(
                      child: Image.asset(
                        colorPreset.imageAsset!,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        color: colorPreset.scrimColor.withValues(alpha: colorPreset.scrimOpacity),
                      ),
                    ),
                  ],
                  SafeArea(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.space5,
                        colorPreset.isImageTheme ? kToolbarHeight + AppSpacing.space2 : AppSpacing.space4,
                        AppSpacing.space5,
                        AppSpacing.space12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title input
                          TextField(
                            controller: _titleController,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                            decoration: InputDecoration(
                              hintText: AppStrings.noteTitleHint,
                              hintStyle: theme.textTheme.headlineSmall?.copyWith(
                                color: secondaryTextColor.withValues(alpha: 0.7),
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
                          AppSpacing.gapH8,

                          // Time and character count: October 15 9:24 PM | 8 characters
                          SizedBox(
                            width: double.infinity,
                            child: Row(
                              children: [
                                Text(
                                  DateFormatter.formatDetailDateTime(editor.updatedAt),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: secondaryTextColor,
                                  ),
                                ),
                                AppSpacing.gapW12,
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: secondaryTextColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                AppSpacing.gapW12,
                                Text(
                                  '${editor.content.length} ${editor.content.length == 1 ? 'character' : 'characters'}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: secondaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppSpacing.gapH16,

                          // Content input
                          TextField(
                            controller: _contentController,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: textColor,
                              height: 1.5,
                            ),
                            decoration: InputDecoration(
                              hintText: AppStrings.noteContentHint,
                              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                                color: secondaryTextColor.withValues(alpha: 0.7),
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
                          AppSpacing.gapH48,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
