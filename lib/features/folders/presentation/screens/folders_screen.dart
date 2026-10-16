import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../notes/presentation/providers/notes_provider.dart';
import '../../../notes/presentation/widgets/confirmation_dialog.dart';
import '../../../notes/presentation/widgets/empty_notes_view.dart';
import '../../domain/entities/folder_entity.dart';
import '../providers/folders_provider.dart';
import '../widgets/add_edit_folder_dialog.dart';
import '../widgets/folder_tile.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key});

  Future<void> _showAddFolder(BuildContext context) async {
    final result = await AddEditFolderDialog.show(context);
    if (result != null && context.mounted) {
      final foldersProvider = context.read<FoldersProvider>();
      final messenger = ScaffoldMessenger.of(context);
      await foldersProvider.addFolder(
        result['name'] as String,
        colorIndex: result['colorIndex'] as int,
      );
      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(AppStrings.snackbarFolderCreated),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showEditFolder(BuildContext context, FolderEntity folder) async {
    final result = await AddEditFolderDialog.show(context, folder: folder);
    if (result != null && context.mounted) {
      final foldersProvider = context.read<FoldersProvider>();
      final messenger = ScaffoldMessenger.of(context);
      await foldersProvider.editFolder(
        folder.id,
        result['name'] as String,
        colorIndex: result['colorIndex'] as int,
      );
      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(AppStrings.snackbarFolderUpdated),
            behavior: SnackBarBehavior.floating,
          ),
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
      final messenger = ScaffoldMessenger.of(context);
      await notesProvider.removeFolderFromNotes(folder.id);
      await foldersProvider.deleteFolder(folder.id);

      if (context.mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(AppStrings.snackbarFolderDeleted),
            behavior: SnackBarBehavior.floating,
          ),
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
      appBar: AppBar(
        title: Text(
          AppStrings.titleFolders,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.folderPlus, size: AppDimensions.iconStandard),
            tooltip: AppStrings.actionAddFolder,
            onPressed: () => _showAddFolder(context),
          ),
          AppSpacing.gapW8,
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFolder(context),
        icon: const Icon(LucideIcons.plus, size: AppDimensions.iconStandard),
        label: const Text(AppStrings.actionAddFolder),
      ),
      body: CustomScrollView(
        physics: const SmoothMaterialScrollPhysics(),
        slivers: [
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
                  notesProvider.setSelectedFolder(null);
                  foldersProvider.selectFolder(null);
                  context.pop();
                },
              ),
            ),
          ),

          const SliverToBoxAdapter(child: AppSpacing.gapH12),

          if (folders.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyNotesView(
                icon: LucideIcons.folderClosed,
                title: AppStrings.emptyFoldersTitle,
                subtitle: AppStrings.emptyFoldersSubtitle,
                action: FilledButton.icon(
                  onPressed: () => _showAddFolder(context),
                  icon: const Icon(LucideIcons.plus, size: AppDimensions.iconSmall),
                  label: const Text(AppStrings.actionAddFolder),
                ),
              ),
            )
          else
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

          const SliverToBoxAdapter(child: AppSpacing.gapH48),
        ],
      ),
    );
  }
}
