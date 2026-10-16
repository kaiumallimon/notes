import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_snack_bar.dart';
import '../../../notes/presentation/providers/notes_provider.dart';
import '../../../notes/presentation/widgets/confirmation_dialog.dart';
import '../../../notes/presentation/widgets/empty_notes_view.dart';
import '../../domain/entities/folder_entity.dart';
import '../providers/folders_provider.dart';
import '../widgets/add_edit_folder_bottom_sheet.dart';
import '../widgets/folder_tile.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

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

    return Scaffold(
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
        physics: const SmoothMaterialScrollPhysics(),
        slivers: [
          // 1. Material 3 SliverAppBar with Large Collapsible Title matching Notes & Tasks
          SliverAppBar(
            pinned: true,
            toolbarHeight: AppDimensions.appBarHeight,
            expandedHeight: AppDimensions.sliverAppBarExpandedHeight,
            backgroundColor: colorScheme.surface,
            scrolledUnderElevation: 2,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: AppStrings.tooltipBack,
              onPressed: () {
                AppHaptics.lightImpact();
                context.pop();
              },
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.create_new_folder_outlined, size: AppDimensions.iconStandard),
                tooltip: AppStrings.actionAddFolder,
                onPressed: () {
                  AppHaptics.lightImpact();
                  _showAddFolder(context);
                },
              ),
              AppSpacing.gapW8,
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 56.0,
                bottom: AppSpacing.space4,
              ),
              title: Text(
                AppStrings.titleFolders,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: AppSpacing.gapH8),

          // 'All Folders' option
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

          if (folders.isEmpty)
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
                      '${folders.length}',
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
              sliver: SliverList.separated(
                itemCount: folders.length,
                separatorBuilder: (_, _) => AppSpacing.gapH8,
                itemBuilder: (context, index) {
                  final folder = folders[index];
                  final noteCount = notesProvider.getNoteCountInFolder(folder.id);
                  final isSelected = selectedFolderId == folder.id;

                  return FolderTile(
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
              ),
            ),
          ],

          const SliverToBoxAdapter(child: AppSpacing.gapH48),
        ],
      ),
    );
  }
}
