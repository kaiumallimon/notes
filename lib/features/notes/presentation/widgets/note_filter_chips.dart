import 'package:flutter/material.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';

class NoteFilterChips extends StatelessWidget {
  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onTagSelected;

  const NoteFilterChips({
    super.key,
    required this.tags,
    required this.selectedTag,
    required this.onTagSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      height: AppDimensions.standardChipHeight + AppSpacing.space2,
      child: ListView.separated(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.paddingScreenHorizontal,
        itemCount: tags.length + 1,
        separatorBuilder: (context, index) => AppSpacing.gapW8,
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedTag == null;
            return FilterChip(
              label: const Text(AppStrings.filterAll),
              selected: isSelected,
              onSelected: (_) => onTagSelected(null),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.radiusFull,
              ),
              showCheckmark: false,
              selectedColor: colorScheme.secondaryContainer,
              labelStyle: theme.textTheme.labelMedium?.copyWith(
                color: isSelected ? colorScheme.onSecondaryContainer : colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          }

          final tag = tags[index - 1];
          final isSelected = selectedTag == tag;

          return FilterChip(
            label: Text('#$tag'),
            selected: isSelected,
            onSelected: (_) => onTagSelected(tag),
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadius.radiusFull,
            ),
            showCheckmark: false,
            selectedColor: colorScheme.secondaryContainer,
            labelStyle: theme.textTheme.labelMedium?.copyWith(
              color: isSelected ? colorScheme.onSecondaryContainer : colorScheme.onSurfaceVariant,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          );
        },
      ),
    );
  }
}
