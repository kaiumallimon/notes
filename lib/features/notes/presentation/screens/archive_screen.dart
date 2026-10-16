import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_staggered_grid.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notesProvider = context.watch<NotesProvider>();
    final isGridView = context.watch<SettingsProvider>().isGridView;
    final archived = notesProvider.archivedNotes;
    final pinned = archived.where((n) => n.isPinned).toList();
    final others = archived.where((n) => !n.isPinned).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.titleArchive),
      ),
      body: archived.isEmpty
          ? const EmptyNotesView(
              icon: Icons.archive_outlined,
              title: AppStrings.emptyArchiveTitle,
              subtitle: AppStrings.emptyArchiveSubtitle,
            )
          : CustomScrollView(
              physics: const SmoothMaterialScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(
                  child: AppSpacing.gapH8,
                ),
                ...NoteStaggeredGrid.buildSlivers(
                  context: context,
                  pinnedNotes: pinned,
                  otherNotes: others,
                  isGridView: isGridView,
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
