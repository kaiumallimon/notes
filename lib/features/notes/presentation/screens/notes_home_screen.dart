import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_segmented_button.dart';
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
                icon: const Icon(Icons.folder_outlined, size: AppDimensions.iconStandard),
                tooltip: AppStrings.tooltipFolders,
                onPressed: () {
                  AppHaptics.selectionClick();
                  context.push(AppRoutes.folders);
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: AppDimensions.iconStandard),
                tooltip: AppStrings.tooltipSettings,
                onPressed: () {
                  AppHaptics.selectionClick();
                  context.push(AppRoutes.settings);
                },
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

          // 2. Top Controls: Search Bar, Segmented Filter Chips & Tags
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.paddingScreenHorizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSpacing.gapH8,

                  // Material 3 Search Bar (no borders, compact icon-to-text spacing)
                  Container(
                    height: 48.0,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: AppRadius.radiusFull,
                    ),
                    alignment: Alignment.center,
                    child: TextField(
                      controller: _searchController,
                      onChanged: notesProvider.setSearchQuery,
                      textAlignVertical: TextAlignVertical.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: AppStrings.searchHint,
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.outline,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 14.0, right: 8.0),
                          child: Icon(
                            Icons.search_rounded,
                            size: AppDimensions.iconStandard,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 42,
                          minHeight: 48,
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: AppDimensions.iconSmall),
                                tooltip: AppStrings.actionClear,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                onPressed: () {
                                  AppHaptics.selectionClick();
                                  _searchController.clear();
                                  notesProvider.setSearchQuery('');
                                },
                              )
                            : null,
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 48,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
                      ),
                    ),
                  ),

                  // M3 Themed Filter Segmented Button (exact same style as Settings page)
                  if (folders.isNotEmpty) ...[
                    AppSpacing.gapH8,
                    AppSegmentedButton<String?>(
                      height: 40.0,
                      isScrollable: true,
                      emptySelectionAllowed: true,
                      segments: [
                        const ButtonSegment<String?>(
                          value: null,
                          label: Text(AppStrings.filterAll),
                          icon: Icon(Icons.grid_view_rounded, size: AppDimensions.iconSmall),
                        ),
                        for (final folder in folders)
                          ButtonSegment<String?>(
                            value: folder.id,
                            label: Text(folder.name),
                            icon: const Icon(Icons.folder_outlined, size: AppDimensions.iconSmall),
                          ),
                      ],
                      selected: {selectedFolderId},
                      onSelectionChanged: (newSelection) {
                        AppHaptics.selectionClick();
                        final newId = newSelection.isEmpty ? null : newSelection.first;
                        notesProvider.setSelectedFolder(newId);
                        foldersProvider.selectFolder(newId);
                      },
                    ),
                  ],

                  // Tags horizontal filter list
                  if (notesProvider.allTags.isNotEmpty) ...[
                    AppSpacing.gapH8,
                    NoteFilterChips(
                      tags: notesProvider.allTags,
                      selectedTag: notesProvider.selectedTag,
                      onTagSelected: (tag) {
                        AppHaptics.selectionClick();
                        notesProvider.setSelectedTag(tag);
                      },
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
                icon: Icons.notes_rounded,
                title: AppStrings.emptyNotesTitle,
                subtitle: AppStrings.emptyNotesSubtitle,
                action: FilledButton.icon(
                  onPressed: () {
                    AppHaptics.lightImpact();
                    context.push(AppRoutes.editor);
                  },
                  icon: const Icon(Icons.add_rounded, size: AppDimensions.iconSmall),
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
              onPinTap: (id) {
                AppHaptics.lightImpact();
                notesProvider.togglePin(id);
              },
            ),
        ],
      ),
    );
  }
}
