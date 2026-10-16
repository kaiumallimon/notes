import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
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
  }

  @override
  void dispose() {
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
              titlePadding: const EdgeInsets.only(
                left: AppSpacing.space4,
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

                  // Search Bar with in-place live filtering & layout toggle
                  Container(
                    height: AppDimensions.searchBarHeight,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: AppRadius.radiusFull,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.search,
                          size: AppDimensions.iconStandard,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        AppSpacing.gapW12,
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: AppStrings.searchHint,
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.outline,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                            onChanged: notesProvider.setSearchQuery,
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: const Icon(LucideIcons.x, size: AppDimensions.iconSmall),
                            onPressed: () {
                              _searchController.clear();
                              notesProvider.setSearchQuery('');
                            },
                          ),
                        IconButton(
                          icon: Icon(
                            settingsProvider.isGridView ? LucideIcons.layoutGrid : LucideIcons.list,
                            size: AppDimensions.iconStandard,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          tooltip: AppStrings.tooltipToggleLayout,
                          onPressed: () => settingsProvider.toggleGridView(),
                        ),
                      ],
                    ),
                  ),

                  // Active Folder Filter Indicator
                  if (activeFolder != null) ...[
                    AppSpacing.gapH8,
                    Row(
                      children: [
                        InputChip(
                          avatar: Icon(
                            LucideIcons.folder,
                            size: AppDimensions.iconSmall,
                            color: colorScheme.primary,
                          ),
                          label: Text('${AppStrings.filterFolderPrefix}${activeFolder.name}'),
                          onDeleted: () {
                            notesProvider.setSelectedFolder(null);
                            foldersProvider.selectFolder(null);
                          },
                          deleteIcon: const Icon(LucideIcons.x, size: AppDimensions.iconSmall),
                          backgroundColor: colorScheme.secondaryContainer,
                          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
                        ),
                      ],
                    ),
                  ],

                  AppSpacing.gapH12,

                  // Material 3 Filter Segmented Button (All / Pinned / Recent)
                  AppSegmentedButton<NoteFilterType>(
                    segments: const [
                      ButtonSegment(
                        value: NoteFilterType.all,
                        label: Text(AppStrings.filterAll),
                        icon: Icon(LucideIcons.layoutGrid, size: AppDimensions.iconSmall),
                      ),
                      ButtonSegment(
                        value: NoteFilterType.pinned,
                        label: Text(AppStrings.filterPinned),
                        icon: Icon(LucideIcons.pin, size: AppDimensions.iconSmall),
                      ),
                      ButtonSegment(
                        value: NoteFilterType.recent,
                        label: Text(AppStrings.filterRecent),
                        icon: Icon(LucideIcons.clock, size: AppDimensions.iconSmall),
                      ),
                    ],
                    selected: {notesProvider.filterType},
                    onSelectionChanged: (selected) {
                      notesProvider.setFilterType(selected.first);
                    },
                  ),

                  AppSpacing.gapH8,

                  // Tags horizontal filter list
                  NoteFilterChips(
                    tags: notesProvider.allTags,
                    selectedTag: notesProvider.selectedTag,
                    onTagSelected: notesProvider.setSelectedTag,
                  ),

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
