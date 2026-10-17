import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../notes/presentation/providers/notes_provider.dart';
import '../../../notes/presentation/widgets/confirmation_dialog.dart';
import '../../../notes/presentation/widgets/empty_notes_view.dart';
import '../../domain/entities/folder_entity.dart';
import '../providers/folders_provider.dart';
import '../widgets/add_edit_folder_bottom_sheet.dart';
import '../widgets/folder_tile.dart';

class FoldersScreen extends StatefulWidget {
  const FoldersScreen({super.key});

  @override
  State<FoldersScreen> createState() => _FoldersScreenState();
}

class _FoldersScreenState extends State<FoldersScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _showAddFolder(BuildContext context) async {
    final result = await AddEditFolderBottomSheet.show(context);
    if (result != null && context.mounted) {
      final foldersProvider = context.read<FoldersProvider>();
      await foldersProvider.addFolder(
        result['name'] as String,
        colorIndex: result['colorIndex'] as int,
      );
      if (context.mounted) {
        AppSnackBar.show(
          context,
          message: AppStrings.snackbarFolderCreated,
          icon: Icons.create_new_folder_outlined,
        );
      }
    }
  }

  Future<void> _showEditFolder(BuildContext context, FolderEntity folder) async {
    final result = await AddEditFolderBottomSheet.show(context, folder: folder);
    if (result != null && context.mounted) {
      final foldersProvider = context.read<FoldersProvider>();
      await foldersProvider.editFolder(
        folder.id,
        result['name'] as String,
        colorIndex: result['colorIndex'] as int,
      );
      if (context.mounted) {
        AppSnackBar.show(
          context,
          message: AppStrings.snackbarFolderUpdated,
          icon: Icons.folder_outlined,
        );
      }
    }
  }

  Future<void> _confirmDeleteFolder(BuildContext context, FolderEntity folder) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: AppStrings.dialogDeleteFolderTitle,
      message: AppStrings.dialogDeleteFolderMessage,
      confirmLabel: AppStrings.actionDelete,
      isDestructive: true,
    );

    if (confirmed && context.mounted) {
      final notesProvider = context.read<NotesProvider>();
      final foldersProvider = context.read<FoldersProvider>();
      await notesProvider.removeFolderFromNotes(folder.id);
      await foldersProvider.deleteFolder(folder.id);

      if (context.mounted) {
        AppSnackBar.show(
          context,
          message: AppStrings.snackbarFolderDeleted,
          icon: Icons.folder_delete_outlined,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foldersProvider = context.watch<FoldersProvider>();
    final notesProvider = context.watch<NotesProvider>();

    final folders = foldersProvider.folders;
    final selectedFolderId = notesProvider.selectedFolderId;

    final query = _searchController.text.trim().toLowerCase();
    final filteredFolders = query.isEmpty
        ? folders
        : folders.where((f) => f.name.toLowerCase().contains(query)).toList();
    final showAllFolders = query.isEmpty || AppStrings.folderAllNotes.toLowerCase().contains(query);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppStrings.titleFolders,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        onPressed: () {
          AppHaptics.lightImpact();
          _showAddFolder(context);
        },
        tooltip: AppStrings.actionAddFolder,
        child: const Icon(Icons.create_new_folder_outlined, size: AppDimensions.iconStandard),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // 1. Material 3 Search Bar (similar to Notes page)
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.paddingScreenHorizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSpacing.gapH8,
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _searchFocusNode.requestFocus(),
                    child: Container(
                      height: 48.0,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: AppRadius.radiusFull,
                      ),
                      padding: const EdgeInsets.only(left: 16.0, right: 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 22.0,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(
                            child: Theme(
                              data: theme.copyWith(
                                inputDecorationTheme: const InputDecorationTheme(
                                  filled: false,
                                  fillColor: Colors.transparent,
                                ),
                              ),
                              child: TextField(
                                focusNode: _searchFocusNode,
                                controller: _searchController,
                                textInputAction: TextInputAction.search,
                                maxLines: 1,
                                textAlignVertical: TextAlignVertical.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                ),
                                decoration: InputDecoration(
                                  hintText: AppStrings.searchFoldersHint,
                                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                  filled: false,
                                  fillColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  isDense: true,
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close_rounded, size: AppDimensions.iconSmall),
                              tooltip: AppStrings.actionClear,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                              onPressed: () {
                                AppHaptics.selectionClick();
                                _searchController.clear();
                              },
                            )
                          else
                            const SizedBox(width: 8.0),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.gapH16,
                ],
              ),
            ),
          ),

          // 2. 'All Folders' option (when query matches)
          if (showAllFolders) ...[
            SliverPadding(
              padding: AppSpacing.paddingScreenHorizontal,
              sliver: SliverToBoxAdapter(
                child: FolderTile(
                  folder: null,
                  noteCount: notesProvider.allActiveNotesCount,
                  isSelected: selectedFolderId == null,
                  onTap: () {
                    AppHaptics.selectionClick();
                    notesProvider.setSelectedFolder(null);
                    foldersProvider.selectFolder(null);
                    context.pop();
                  },
                ),
              ),
            ),
            const SliverToBoxAdapter(child: AppSpacing.gapH16),
          ],

          // 3. Search empty state / folder list
          if (query.isNotEmpty && filteredFolders.isEmpty && !showAllFolders)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyNotesView(
                icon: Icons.search_off_rounded,
                title: AppStrings.emptySearchTitle,
                subtitle: AppStrings.emptySearchSubtitle,
              ),
            )
          else if (folders.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyNotesView(
                icon: Icons.folder_open_rounded,
                title: AppStrings.emptyFoldersTitle,
                subtitle: AppStrings.emptyFoldersSubtitle,
                action: FilledButton.icon(
                  onPressed: () {
                    AppHaptics.lightImpact();
                    _showAddFolder(context);
                  },
                  icon: const Icon(Icons.add_rounded, size: AppDimensions.iconSmall),
                  label: const Text(AppStrings.actionAddFolder),
                ),
              ),
            )
          else ...[
            if (filteredFolders.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space4,
                    vertical: AppSpacing.space2,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.folder_outlined, size: 14, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Text(
                        'MY FOLDERS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${filteredFolders.length}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.outline,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: AppSpacing.paddingScreenHorizontal,
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.space3,
                    crossAxisSpacing: AppSpacing.space3,
                    mainAxisExtent: 128.0,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final folder = filteredFolders[index];
                      final noteCount = notesProvider.getNoteCountInFolder(folder.id);
                      final isSelected = selectedFolderId == folder.id;

                      return FolderTile(
                        isGrid: true,
                        index: index,
                        items: filteredFolders.length,
                        folder: folder,
                        noteCount: noteCount,
                        isSelected: isSelected,
                        onTap: () {
                          AppHaptics.selectionClick();
                          notesProvider.setSelectedFolder(folder.id);
                          foldersProvider.selectFolder(folder.id);
                          context.pop();
                        },
                        onEdit: () => _showEditFolder(context, folder),
                        onDelete: () => _confirmDeleteFolder(context, folder),
                      );
                    },
                    childCount: filteredFolders.length,
                  ),
                ),
              ),
            ],
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 80.0)),
        ],
      ),
    );
  }
}
