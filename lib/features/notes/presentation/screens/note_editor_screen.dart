import 'dart:io';
import 'package:flutter/foundation.dart';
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
import '../../../folders/presentation/providers/folders_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/note_entity.dart';
import '../providers/note_editor_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/color_picker_bottom_sheet.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/rich_content_controller.dart';
import '../widgets/rich_editor_toolbar.dart';

class NoteEditorScreen extends StatefulWidget {
  final NoteEntity? initialNote;
  final ImagePicker? imagePicker;
  final Future<bool> Function(Uri uri)? urlLauncher;

  const NoteEditorScreen({
    super.key,
    this.initialNote,
    this.imagePicker,
    this.urlLauncher,
  });

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final NoteEditorProvider _editorProvider;
  late final TextEditingController _titleController;
  late final RichContentController _contentController;
  late final FocusNode _titleFocusNode;
  late final FocusNode _contentFocusNode;
  late final ScrollController _scrollController;
  TextAlign _contentAlignment = TextAlign.left;

  static TextAlign _parseTextAlign(String align) {
    switch (align) {
      case 'center':
        return TextAlign.center;
      case 'right':
        return TextAlign.right;
      case 'justify':
        return TextAlign.justify;
      case 'left':
      default:
        return TextAlign.left;
    }
  }

  @override
  void initState() {
    super.initState();
    _editorProvider = sl<NoteEditorProvider>()..init(widget.initialNote);
    _contentAlignment = _parseTextAlign(_editorProvider.alignment);
    _titleController = TextEditingController(text: _editorProvider.title);
    _contentController = RichContentController(text: _editorProvider.content);
    _titleFocusNode = FocusNode();
    _contentFocusNode = FocusNode();
    _scrollController = ScrollController();

    _titleController.addListener(() {
      _editorProvider.setTitle(_titleController.text);
    });
    _contentController.addListener(() {
      _editorProvider.setContent(_contentController.text);
      if (mounted) setState(() {});
    });

    _titleFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _contentFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    _contentController.onLinkTap = (url) {
      _contentFocusNode.unfocus();
      _handleLinkTap(url);
    };
    _contentController.onImageTap = (url) {
      _showFullScreenImage(url);
    };
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _titleFocusNode.dispose();
    _contentFocusNode.dispose();
    _scrollController.dispose();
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
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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

  DateTime? _lastLinkLaunchTime;

  Future<void> _handleLinkTap(String rawUrl) async {
    final now = DateTime.now();
    if (_lastLinkLaunchTime != null && now.difference(_lastLinkLaunchTime!) < const Duration(milliseconds: 500)) {
      return;
    }
    _lastLinkLaunchTime = now;
    await _openLink(rawUrl);
  }

  Future<void> _openLink(String rawUrl) async {
    AppHaptics.lightImpact();
    String url = rawUrl.trim();
    if (url.isEmpty) return;

    if (!url.startsWith(RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://')) &&
        !url.startsWith('mailto:') &&
        !url.startsWith('tel:')) {
      url = 'https://$url';
    }

    final uri = Uri.tryParse(url);
    if (uri != null) {
      final launcher = widget.urlLauncher ??
          ((u) async {
            try {
              final launched = await launchUrl(u, mode: LaunchMode.externalApplication);
              if (launched) return true;
            } catch (_) {}
            try {
              final launched = await launchUrl(u, mode: LaunchMode.platformDefault);
              if (launched) return true;
            } catch (_) {}
            return false;
          });
      try {
        final launched = await launcher(uri);
        if (!launched && mounted) {
          AppSnackBar.show(
            context,
            message: 'Could not open link: $rawUrl',
          );
        }
      } catch (_) {
        if (mounted) {
          AppSnackBar.show(
            context,
            message: 'Could not open link: $rawUrl',
          );
        }
      }
    } else if (mounted) {
      AppSnackBar.show(
        context,
        message: 'Invalid link URL: $rawUrl',
      );
    }
  }

  void _showFullScreenImage(String url) {
    AppHaptics.lightImpact();
    FocusScope.of(context).unfocus();
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (ctx) {
        Widget img;
        final isNetwork = url.startsWith('http://') || url.startsWith('https://');
        final isAsset = url.startsWith('assets/');

        if (kIsWeb || isNetwork) {
          img = Image.network(url, fit: BoxFit.contain);
        } else if (isAsset) {
          img = Image.asset(url, fit: BoxFit.contain);
        } else {
          final rawPath = url.startsWith('file://') ? Uri.parse(url).toFilePath() : url;
          img = Image.file(File(rawPath), fit: BoxFit.contain);
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(ctx),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4.0,
              child: img,
            ),
          ),
        );
      },
    );
  }

  Future<void> _showLinkDialog(BuildContext context) async {
    final offset = _contentController.selection.isValid ? _contentController.selection.baseOffset : 0;
    final existingLink = _contentController.getLinkAt(offset);

    final selectedText = existingLink != null ? existingLink.label : _contentController.selectedText;
    final initialUrl = existingLink?.url;

    final result = await showDialog<({String label, String url})>(
      context: context,
      builder: (ctx) => _LinkInputDialog(
        initialText: selectedText,
        initialUrl: initialUrl,
      ),
    );

    if (result != null && mounted) {
      if (existingLink != null) {
        _contentController.editLinkAt(existingLink.start, existingLink.end, result.label, result.url);
      } else {
        _contentController.insertLink(result.label, result.url);
      }
      setState(() {});
    }
  }

  Future<void> _pickImagesFromGallery(BuildContext context) async {
    AppHaptics.lightImpact();
    final picker = widget.imagePicker ?? ImagePicker();
    try {
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        final paths = images.map((img) => img.path).toList();
        _contentController.insertImages(paths);
        if (mounted) setState(() {});
        return;
      }
    } catch (_) {
      try {
        final XFile? image = await picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          _contentController.insertImage(image.name, image.path);
          if (mounted) setState(() {});
        }
      } catch (_) {}
    }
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

          final colorPreset = AppColors.noteColorPresets[editor.colorIndex.clamp(0, AppColors.noteColorPresets.length - 1)];
          final backgroundColor = colorPreset.id == 0 ? colorScheme.surface : colorPreset.resolve(brightness);
          final textColor = colorPreset.resolveTextColor(theme);
          final secondaryTextColor = colorPreset.resolveSecondaryTextColor(theme);
          final isDarkBackground = colorPreset.isImageTheme
              ? (colorPreset.overrideBrightness == Brightness.dark)
              : (brightness == Brightness.dark);
          final systemOverlayStyle = isDarkBackground ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

          final isBodyFocused = _contentFocusNode.hasFocus;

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
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: isBodyFocused
                        ? Row(
                            key: const ValueKey('body_focused_actions'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.undo_rounded),
                                tooltip: 'Undo',
                                color: textColor,
                                onPressed: _contentController.canUndo
                                    ? () {
                                        AppHaptics.lightImpact();
                                        _contentController.undo();
                                        setState(() {});
                                      }
                                    : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.redo_rounded),
                                tooltip: 'Redo',
                                color: textColor,
                                onPressed: _contentController.canRedo
                                    ? () {
                                        AppHaptics.lightImpact();
                                        _contentController.redo();
                                        setState(() {});
                                      }
                                    : null,
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.check_rounded, size: 18),
                                label: const Text('Done'),
                                style: TextButton.styleFrom(
                                  foregroundColor: colorPreset.isImageTheme ? textColor : colorScheme.primary,
                                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                onPressed: () {
                                  AppHaptics.lightImpact();
                                  _contentFocusNode.unfocus();
                                },
                              ),
                              AppSpacing.gapW8,
                            ],
                          )
                        : Row(
                            key: const ValueKey('default_note_actions'),
                            mainAxisSize: MainAxisSize.min,
                            children: [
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
                                            color: editor.folderId != null ? colorScheme.primary : colorScheme.onSurfaceVariant,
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
                                            editor.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
                                            size: AppDimensions.iconSmall,
                                            color: editor.isArchived ? colorScheme.primary : colorScheme.onSurfaceVariant,
                                          ),
                                          AppSpacing.gapW12,
                                          Text(
                                            editor.isArchived ? AppStrings.actionUnarchive : AppStrings.actionArchive,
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
                  ),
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
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.space5,
                              colorPreset.isImageTheme ? kToolbarHeight + AppSpacing.space2 : AppSpacing.space4,
                              AppSpacing.space5,
                              AppSpacing.space8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title input (plain text - rich formatting not available for title)
                                TextField(
                                  controller: _titleController,
                                  focusNode: _titleFocusNode,
                                  scrollPhysics: const NeverScrollableScrollPhysics(),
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
                                      Builder(
                                        builder: (context) {
                                          final count = RichContentController.getVisibleCharacterCount(editor.content);
                                          return Text(
                                            '$count ${count == 1 ? 'character' : 'characters'}',
                                            style: theme.textTheme.bodySmall?.copyWith(
                                              color: secondaryTextColor,
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                AppSpacing.gapH16,

                                // Rich Content input
                                TextField(
                                  controller: _contentController,
                                  focusNode: _contentFocusNode,
                                  textAlign: _contentAlignment,
                                  scrollPhysics: const NeverScrollableScrollPhysics(),
                                  inputFormatters: [
                                    RichListTextInputFormatter(),
                                  ],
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
                                  onTap: () {
                                    final sel = _contentController.selection;
                                    final link = sel.isValid
                                        ? (_contentController.getLinkAt(sel.baseOffset) ?? _contentController.getLinkAt(sel.start))
                                        : null;
                                    if (link != null) {
                                      _contentFocusNode.unfocus();
                                      _handleLinkTap(link.url);
                                    }
                                  },
                                  contextMenuBuilder: (context, editableTextState) {
                                    final sel = _contentController.selection;
                                    final link = sel.isValid
                                        ? (_contentController.getLinkAt(sel.baseOffset) ?? _contentController.getLinkAt(sel.start))
                                        : null;
                                    final buttonItems = editableTextState.contextMenuButtonItems;
                                    if (link != null) {
                                      buttonItems.insert(
                                        0,
                                        ContextMenuButtonItem(
                                          label: 'Open link',
                                          onPressed: () {
                                            ContextMenuController.removeAny();
                                            _openLink(link.url);
                                          },
                                        ),
                                      );
                                      buttonItems.insert(
                                        1,
                                        ContextMenuButtonItem(
                                          label: 'Copy link',
                                          onPressed: () {
                                            ContextMenuController.removeAny();
                                            Clipboard.setData(ClipboardData(text: link.url));
                                            if (mounted) {
                                              AppSnackBar.show(context, message: 'Link copied to clipboard');
                                            }
                                          },
                                        ),
                                      );
                                      buttonItems.insert(
                                        2,
                                        ContextMenuButtonItem(
                                          label: 'Edit link',
                                          onPressed: () async {
                                            ContextMenuController.removeAny();
                                            final result = await showDialog<({String label, String url})>(
                                              context: context,
                                              builder: (ctx) => _LinkInputDialog(
                                                initialText: link.label,
                                                initialUrl: link.url,
                                              ),
                                            );
                                            if (result != null && mounted) {
                                              _contentController.editLinkAt(link.start, link.end, result.label, result.url);
                                              setState(() {});
                                            }
                                          },
                                        ),
                                      );
                                      buttonItems.insert(
                                        3,
                                        ContextMenuButtonItem(
                                          label: 'Remove link',
                                          onPressed: () {
                                            ContextMenuController.removeAny();
                                            _contentController.removeLinkAt(link.start, link.end);
                                            setState(() {});
                                          },
                                        ),
                                      );
                                    }
                                    return AdaptiveTextSelectionToolbar.buttonItems(
                                      anchors: editableTextState.contextMenuAnchors,
                                      buttonItems: buttonItems,
                                    );
                                  },
                                ),
                                AppSpacing.gapH16,

                                // Tappable area below note content to focus and scroll freely
                                GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: () {
                                    if (!_contentFocusNode.hasFocus) {
                                      _contentFocusNode.requestFocus();
                                      _contentController.selection = TextSelection.collapsed(
                                        offset: _contentController.text.length,
                                      );
                                    }
                                  },
                                  child: const SizedBox(
                                    height: 200,
                                    width: double.infinity,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Rich Editor Toolbar pinned at bottom above keyboard when cursor is in editor body
                        if (isBodyFocused)
                          RichEditorToolbar(
                            controller: _contentController,
                            currentAlignment: _contentAlignment,
                            onAlignmentChanged: (align) {
                              setState(() {
                                _contentAlignment = align;
                              });
                              _editorProvider.setAlignment(align.name);
                            },
                            onInsertLink: () => _showLinkDialog(context),
                            onInsertImage: () => _pickImagesFromGallery(context),
                            isImageTheme: colorPreset.isImageTheme,
                          ),
                      ],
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

class _LinkInputDialog extends StatefulWidget {
  final String initialText;
  final String? initialUrl;

  const _LinkInputDialog({required this.initialText, this.initialUrl});

  @override
  State<_LinkInputDialog> createState() => _LinkInputDialogState();
}

class _LinkInputDialogState extends State<_LinkInputDialog> {
  late final TextEditingController _textController;
  late final TextEditingController _urlController;
  late final FocusNode _urlFocusNode;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.initialText);
    _urlController = TextEditingController(text: widget.initialUrl ?? 'https://');
    _urlFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _textController.dispose();
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final rawLabel = _textController.text.trim();
    final rawUrl = _urlController.text.trim();
    if (rawUrl.isEmpty || rawUrl == 'https://') {
      Navigator.pop(context);
      return;
    }
    final label = rawLabel.isEmpty ? rawUrl : rawLabel;
    Navigator.pop(context, (label: label, url: rawUrl));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialUrl != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Link' : 'Insert Link'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _textController,
              autofocus: widget.initialText.isEmpty,
              decoration: const InputDecoration(
                labelText: 'Display Text',
                hintText: 'e.g. Google Search',
              ),
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _urlFocusNode.requestFocus(),
            ),
            AppSpacing.gapH12,
            TextField(
              controller: _urlController,
              focusNode: _urlFocusNode,
              autofocus: widget.initialText.isNotEmpty,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL',
                hintText: 'https://...',
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            Navigator.pop(context);
          },
          child: const Text(AppStrings.actionCancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Insert'),
        ),
      ],
    );
  }
}
