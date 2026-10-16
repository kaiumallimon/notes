import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/widgets/app_more_menu.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_filter_chips.dart';
import '../widgets/note_staggered_grid.dart';

class NotesHomeScreen extends StatelessWidget {
  const NotesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notesProvider = context.watch<NotesProvider>();
    final settingsProvider = context.watch<SettingsProvider>();

    final pinnedNotes = notesProvider.pinnedNotes;
    final otherNotes = notesProvider.otherNotes;
    final hasNotes = pinnedNotes.isNotEmpty || otherNotes.isNotEmpty;

    final bodyContent = notesProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : !hasNotes
            ? EmptyNotesView(
                icon: LucideIcons.fileText,
                title: AppStrings.emptyNotesTitle,
                subtitle: AppStrings.emptyNotesSubtitle,
                action: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.editor),
                  icon: const Icon(LucideIcons.plus, size: AppDimensions.iconSmall),
                  label: const Text(AppStrings.titleNewNote),
                ),
              )
            : Column(
                children: [
                  AppSpacing.gapH8,
                  NoteFilterChips(
                    tags: notesProvider.allTags,
                    selectedTag: notesProvider.selectedTag,
                    onTagSelected: notesProvider.setSelectedTag,
                  ),
                  AppSpacing.gapH8,
                  Expanded(
                    child: NoteStaggeredGrid(
                      pinnedNotes: pinnedNotes,
                      otherNotes: otherNotes,
                      isGridView: settingsProvider.isGridView,
                      onNoteTap: (note) => context.push(AppRoutes.editor, extra: note),
                      onPinTap: notesProvider.togglePin,
                    ),
                  ),
                ],
              );

    return Scaffold(
      appBar: _buildAppBar(context, settingsProvider),
      body: bodyContent,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, SettingsProvider settings) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppBar(
      title: Text(
        AppStrings.appName,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(LucideIcons.search, size: AppDimensions.iconStandard),
          tooltip: AppStrings.tooltipSearch,
          onPressed: () => context.push(AppRoutes.search),
        ),
        IconButton(
          icon: Icon(
            settings.isGridView ? LucideIcons.layoutGrid : LucideIcons.list,
            size: AppDimensions.iconStandard,
          ),
          tooltip: AppStrings.tooltipToggleLayout,
          onPressed: () => settings.toggleGridView(),
        ),
        const AppMoreMenu(),
        AppSpacing.gapW8,
      ],
    );
  }
}
