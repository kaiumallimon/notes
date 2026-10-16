import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../folders/presentation/providers/folders_provider.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_filter_chips.dart';
import '../widgets/note_staggered_grid.dart';

class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key});

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final notesProvider = context.watch<NotesProvider>();
    final settingsProvider = context.watch<SettingsProvider>();
    final foldersProvider = context.watch<FoldersProvider>();

    final folders = foldersProvider.folders;
    final selectedFolderId = notesProvider.selectedFolderId;
    final pinnedNotes = notesProvider.pinnedNotes;
    final otherNotes = notesProvider.otherNotes;
    final hasNotes = pinnedNotes.isNotEmpty || otherNotes.isNotEmpty;

    // Resolve active folder title if filtered
    final activeFolder = foldersProvider.selectedFolder;
    final screenTitle = activeFolder != null ? activeFolder.name : AppStrings.appName;

    return Scaffold(
      body: CustomScrollView(
        physics: const SmoothMaterialScrollPhysics(),
        slivers: [
          // 1. Material 3 SliverAppBar with Large Collapsible Title
          SliverAppBar(
            pinned: true,
            toolbarHeight: AppDimensions.appBarHeight,
            expandedHeight: AppDimensions.sliverAppBarExpandedHeight,
            backgroundColor: colorScheme.surface,
            scrolledUnderElevation: 2,
            actions: [
              IconButton(
                icon: const Icon(LucideIcons.folder, size: AppDimensions.iconStandard),
                tooltip: AppStrings.tooltipFolders,
                onPressed: () => context.push(AppRoutes.folders),
              ),
              IconButton(
                icon: const Icon(LucideIcons.settings, size: AppDimensions.iconStandard),
                tooltip: AppStrings.tooltipSettings,
                onPressed: () => context.push(AppRoutes.settings),
              ),
              AppSpacing.gapW8,
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: AppSpacing.space4,
                bottom: AppSpacing.space4,
              ),
              title: Text(
                screenTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),

          // 2. Top Controls: Search Bar, Active Folder Chip, Segmented Filter & Tags
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.paddingScreenHorizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSpacing.gapH8,

                  // Material 3 Search TextField
                  TextField(
                    controller: _searchController,
                    onChanged: notesProvider.setSearchQuery,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: AppStrings.searchHint,
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.outline,
                      ),
                      prefixIcon: Icon(
                        LucideIcons.search,
                        size: AppDimensions.iconSmall,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(LucideIcons.x, size: AppDimensions.iconSmall),
                              tooltip: AppStrings.actionClear,
                              onPressed: () {
                                _searchController.clear();
                                notesProvider.setSearchQuery('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHigh,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.space4,
                        vertical: AppSpacing.space3,
                      ),
                      border: const OutlineInputBorder(
                        borderRadius: AppRadius.radiusFull,
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: const OutlineInputBorder(
                        borderRadius: AppRadius.radiusFull,
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadius.radiusFull,
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  // Compact Horizontal Folder Selector
                  if (folders.isNotEmpty) ...[
                    AppSpacing.gapH8,
                    SizedBox(
                      height: 34.0,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: folders.length,
                        separatorBuilder: (_, _) => AppSpacing.gapW8,
                        itemBuilder: (context, index) {
                          final folder = folders[index];
                          final isSelected = selectedFolderId == folder.id;
                          final noteCount = notesProvider.getNoteCountInFolder(folder.id);
                          final folderColor = folder.colorIndex > 0 &&
                                  folder.colorIndex < AppColors.noteColorPresets.length
                              ? AppColors.noteColorPresets[folder.colorIndex]
                                  .resolve(theme.brightness)
                              : colorScheme.primary;

                          return Material(
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.surfaceContainerHigh,
                            borderRadius: AppRadius.radiusFull,
                            child: InkWell(
                              borderRadius: AppRadius.radiusFull,
                              onTap: () {
                                if (isSelected) {
                                  // Clicking selected folder unselects it and returns back to all
                                  notesProvider.setSelectedFolder(null);
                                  foldersProvider.selectFolder(null);
                                } else {
                                  // Select this folder
                                  notesProvider.setSelectedFolder(folder.id);
                                  foldersProvider.selectFolder(folder.id);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.space3,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: AppRadius.radiusFull,
                                  border: Border.all(
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colorScheme.outlineVariant
                                            .withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      LucideIcons.folder,
                                      size: AppDimensions.iconSmall,
                                      color: isSelected
                                          ? colorScheme.onPrimary
                                          : folderColor,
                                    ),
                                    AppSpacing.gapW8,
                                    Text(
                                      folder.name,
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: isSelected
                                            ? colorScheme.onPrimary
                                            : colorScheme.onSurface,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    if (noteCount > 0) ...[
                                      AppSpacing.gapW8,
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? colorScheme.onPrimary
                                                  .withValues(alpha: 0.25)
                                              : colorScheme
                                                  .surfaceContainerHighest,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '$noteCount',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            fontSize: 10,
                                            color: isSelected
                                                ? colorScheme.onPrimary
                                                : colorScheme.outline,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  // Tags horizontal filter list
                  if (notesProvider.allTags.isNotEmpty) ...[
                    AppSpacing.gapH8,
                    NoteFilterChips(
                      tags: notesProvider.allTags,
                      selectedTag: notesProvider.selectedTag,
                      onTagSelected: notesProvider.setSelectedTag,
                    ),
                  ],

                  AppSpacing.gapH8,
                ],
              ),
            ),
          ),

          // 3. Notes Body: Loading, Empty State, or Dynamic Masonry Grid
          if (notesProvider.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (!hasNotes)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyNotesView(
                icon: LucideIcons.fileText,
                title: AppStrings.emptyNotesTitle,
                subtitle: AppStrings.emptyNotesSubtitle,
                action: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.editor),
                  icon: const Icon(LucideIcons.plus, size: AppDimensions.iconSmall),
                  label: const Text(AppStrings.titleNewNote),
                ),
              ),
            )
          else
            ...NoteStaggeredGrid.buildSlivers(
              context: context,
              pinnedNotes: pinnedNotes,
              otherNotes: otherNotes,
              isGridView: settingsProvider.isGridView,
              onNoteTap: (note) => context.push(AppRoutes.editor, extra: note),
              onPinTap: notesProvider.togglePin,
            ),
        ],
      ),
    );
  }
}
