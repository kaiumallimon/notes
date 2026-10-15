import 'package:flutter/material.dart';
import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/motion_physics.dart';
import '../../domain/entities/note_entity.dart';
import 'note_card.dart';

class NoteStaggeredGrid extends StatelessWidget {
  final List<NoteEntity> pinnedNotes;
  final List<NoteEntity> otherNotes;
  final bool isGridView;
  final ValueChanged<NoteEntity> onNoteTap;
  final ValueChanged<String> onPinTap;

  const NoteStaggeredGrid({
    super.key,
    required this.pinnedNotes,
    required this.otherNotes,
    required this.isGridView,
    required this.onNoteTap,
    required this.onPinTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final columns = AppBreakpoints.getNoteGridColumns(context, isGridView: isGridView);

    final hasPinned = pinnedNotes.isNotEmpty;
    final hasOthers = otherNotes.isNotEmpty;

    return CustomScrollView(
      physics: const SmoothMaterialScrollPhysics(),
      slivers: [
        if (hasPinned) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.space4,
                right: AppSpacing.space4,
                top: AppSpacing.space3,
                bottom: AppSpacing.space2,
              ),
              child: Text(
                AppStrings.sectionPinned,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          _buildSliverContent(pinnedNotes, columns),
        ],
        if (hasPinned && hasOthers)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.space4,
                right: AppSpacing.space4,
                top: AppSpacing.space5,
                bottom: AppSpacing.space2,
              ),
              child: Text(
                AppStrings.sectionOthers,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.outline,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        if (hasOthers) _buildSliverContent(otherNotes, columns),
        const SliverToBoxAdapter(
          child: AppSpacing.gapH48,
        ),
      ],
    );
  }

  Widget _buildSliverContent(List<NoteEntity> notes, int columns) {
    if (columns == 1) {
      return SliverPadding(
        padding: AppSpacing.paddingScreenHorizontal,
        sliver: SliverList.separated(
          itemCount: notes.length,
          separatorBuilder: (context, index) => AppSpacing.gapH12,
          itemBuilder: (context, index) {
            final note = notes[index];
            return NoteCard(
              note: note,
              onTap: () => onNoteTap(note),
              onPinTap: () => onPinTap(note.id),
            );
          },
        ),
      );
    }

    return SliverPadding(
      padding: AppSpacing.paddingScreenHorizontal,
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: AppSpacing.space3,
          crossAxisSpacing: AppSpacing.space3,
          childAspectRatio: 0.85,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = notes[index];
            return NoteCard(
              note: note,
              onTap: () => onNoteTap(note),
              onPinTap: () => onPinTap(note.id),
            );
          },
          childCount: notes.length,
        ),
      ),
    );
  }
}
