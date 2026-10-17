import 'package:flutter/material.dart';
import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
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

  static List<Widget> buildSlivers({
    required BuildContext context,
    required List<NoteEntity> pinnedNotes,
    required List<NoteEntity> otherNotes,
    required bool isGridView,
    required ValueChanged<NoteEntity> onNoteTap,
    required ValueChanged<String> onPinTap,
  }) {
    final theme = Theme.of(context);
    final columns = AppBreakpoints.getNoteGridColumns(context, isGridView: isGridView);

    final hasPinned = pinnedNotes.isNotEmpty;
    final hasOthers = otherNotes.isNotEmpty;
    final slivers = <Widget>[];

    if (hasPinned) {
      slivers.add(
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.space4,
              right: AppSpacing.space4,
              top: AppSpacing.space3,
              bottom: AppSpacing.space2,
            ),
            child: Row(
              children: [
                Text(
                  AppStrings.sectionPinned,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                AppSpacing.gapW8,
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${pinnedNotes.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      // Pinned notes are always rendered full-width (1 per row)
      slivers.add(_buildDynamicContent(pinnedNotes, 1, onNoteTap, onPinTap));
    }

    if (hasPinned && hasOthers) {
      slivers.add(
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
      );
    }

    if (hasOthers) {
      slivers.add(_buildDynamicContent(otherNotes, columns, onNoteTap, onPinTap));
    }

    slivers.add(
      const SliverToBoxAdapter(
        child: AppSpacing.gapH48,
      ),
    );

    return slivers;
  }

  static Widget _buildDynamicContent(
    List<NoteEntity> notes,
    int columns,
    ValueChanged<NoteEntity> onNoteTap,
    ValueChanged<String> onPinTap,
  ) {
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

    // 2-column dynamic height masonry layout
    final leftItems = <({int index, NoteEntity note})>[];
    final rightItems = <({int index, NoteEntity note})>[];
    for (int i = 0; i < notes.length; i++) {
      if (i % 2 == 0) {
        leftItems.add((index: i, note: notes[i]));
      } else {
        rightItems.add((index: i, note: notes[i]));
      }
    }

    return SliverPadding(
      padding: AppSpacing.paddingScreenHorizontal,
      sliver: SliverToBoxAdapter(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (final item in leftItems) ...[
                    NoteCard(
                      items: notes.length,
                      index: item.index,
                      note: item.note,
                      onTap: () => onNoteTap(item.note),
                      onPinTap: () => onPinTap(item.note.id),
                    ),
                    AppSpacing.gapH12,
                  ],
                ],
              ),
            ),
            AppSpacing.gapW12,
            Expanded(
              child: Column(
                children: [
                  for (final item in rightItems) ...[
                    NoteCard(
                      items: notes.length,
                      index: item.index,
                      note: item.note,
                      onTap: () => onNoteTap(item.note),
                      onPinTap: () => onPinTap(item.note.id),
                    ),
                    AppSpacing.gapH12,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
      slivers: buildSlivers(
        context: context,
        pinnedNotes: pinnedNotes,
        otherNotes: otherNotes,
        isGridView: isGridView,
        onNoteTap: onNoteTap,
        onPinTap: onPinTap,
      ),
    );
  }
}
