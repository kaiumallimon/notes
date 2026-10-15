import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_card.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notesProvider = context.watch<NotesProvider>();
    final isGridView = context.watch<SettingsProvider>().isGridView;
    final archived = notesProvider.archivedNotes;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, size: AppDimensions.iconStandard),
          tooltip: AppStrings.tooltipBack,
          onPressed: () => context.pop(),
        ),
        title: const Text(AppStrings.titleArchive),
      ),
      body: archived.isEmpty
          ? const EmptyNotesView(
              icon: LucideIcons.archive,
              title: AppStrings.emptyArchiveTitle,
              subtitle: AppStrings.emptyArchiveSubtitle,
            )
          : Padding(
              padding: AppSpacing.paddingScreenHorizontal,
              child: isGridView
                  ? GridView.builder(
                      physics: const SmoothMaterialScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.space3,
                        crossAxisSpacing: AppSpacing.space3,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: archived.length,
                      itemBuilder: (context, index) {
                        final note = archived[index];
                        return NoteCard(
                          note: note,
                          onTap: () => context.push(AppRoutes.editor, extra: note),
                        );
                      },
                    )
                  : ListView.separated(
                      physics: const SmoothMaterialScrollPhysics(),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
                      itemCount: archived.length,
                      separatorBuilder: (context, index) => AppSpacing.gapH12,
                      itemBuilder: (context, index) {
                        final note = archived[index];
                        return NoteCard(
                          note: note,
                          onTap: () => context.push(AppRoutes.editor, extra: note),
                        );
                      },
                    ),
            ),
    );
  }
}
