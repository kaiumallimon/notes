import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/tasks_provider.dart';

class AddTaskBottomSheet extends StatefulWidget {
  final TaskEntity? initialTask;

  const AddTaskBottomSheet({super.key, this.initialTask});

  static Future<void> show(BuildContext context, {TaskEntity? initialTask}) {
    AppHaptics.lightImpact();
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => AddTaskBottomSheet(initialTask: initialTask),
    );
  }

  @override
  State<AddTaskBottomSheet> createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _subtasksController;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTask?.title ?? '');

    // If initialTask has subtasks, join them with newlines; otherwise fallback to description
    final initialSubtasksText = widget.initialTask != null && widget.initialTask!.hasSubtasks
        ? widget.initialTask!.subtasks.map((s) => s.title).join('\n')
        : (widget.initialTask?.description ?? '');

    _subtasksController = TextEditingController(text: initialSubtasksText);
    _selectedDueDate = widget.initialTask?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subtasksController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    AppHaptics.lightImpact();

    // Parse multiline subtasks
    final rawLines = _subtasksController.text.split('\n');
    final subtaskLines = rawLines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    final List<SubTaskEntity> subtasks = [];
    final existingSubtasks = widget.initialTask?.subtasks ?? const [];

    for (int i = 0; i < subtaskLines.length; i++) {
      final line = subtaskLines[i];
      // Reuse existing id and isDone if editing matching subtask
      final existing = i < existingSubtasks.length ? existingSubtasks[i] : null;
      subtasks.add(
        SubTaskEntity(
          id: existing?.id ?? 'sub_${DateTime.now().microsecondsSinceEpoch}_$i',
          title: line,
          isDone: existing != null && existing.title == line ? existing.isDone : false,
        ),
      );
    }

    final provider = context.read<TasksProvider>();
    if (widget.initialTask != null) {
      final updated = widget.initialTask!.copyWith(
        title: title,
        description: subtaskLines.isNotEmpty ? subtaskLines.join('\n') : '',
        dueDate: _selectedDueDate,
        subtasks: subtasks,
      );
      provider.updateTask(updated);
    } else {
      provider.addTask(
        title,
        description: subtaskLines.isNotEmpty ? subtaskLines.join('\n') : '',
        dueDate: _selectedDueDate,
        subtasks: subtasks,
      );
    }

    Navigator.of(context).pop();
  }

  Future<void> _pickDueDate() async {
    AppHaptics.selectionClick();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
      AppHaptics.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.extraLarge)),
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.space4,
        right: AppSpacing.space4,
        top: AppSpacing.space4,
        bottom: AppSpacing.space4 + viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle pill
          Center(
            child: Container(
              width: AppDimensions.bottomSheetGrabberWidth,
              height: AppDimensions.bottomSheetGrabberHeight,
              margin: const EdgeInsets.only(bottom: AppSpacing.space3),
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: AppRadius.radiusFull,
              ),
            ),
          ),

          // Title field
          TextField(
            controller: _titleController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.taskTitleHint,
              hintStyle: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.outline,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
            ),
            onSubmitted: (_) => _handleSave(),
          ),

          AppSpacing.gapH8,

          // Subtasks Multiline Field
          TextField(
            controller: _subtasksController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 5,
            minLines: 2,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            decoration: InputDecoration(
              hintText: 'Add subtasks (multiline = multiple tasks under this task)',
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.outline,
              ),
              border: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  width: AppDimensions.strokeThin,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  width: AppDimensions.strokeThin,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(
                  color: colorScheme.primary,
                  width: AppDimensions.strokeMedium,
                ),
              ),
              contentPadding: const EdgeInsets.all(AppSpacing.space3),
            ),
          ),

          AppSpacing.gapH12,

          // Actions row (Due Date chip + Add/Save button)
          Row(
            children: [
              FilterChip(
                label: Text(
                  _selectedDueDate != null
                      ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                      : AppStrings.taskDueDate,
                ),
                avatar: Icon(
                  Icons.calendar_today_outlined,
                  size: AppDimensions.iconSmall,
                  color: _selectedDueDate != null ? colorScheme.primary : colorScheme.outline,
                ),
                selected: _selectedDueDate != null,
                onSelected: (_) => _pickDueDate(),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.radiusFull,
                ),
              ),
              if (_selectedDueDate != null) ...[
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: AppDimensions.iconSmall),
                  onPressed: () {
                    AppHaptics.selectionClick();
                    setState(() => _selectedDueDate = null);
                  },
                  visualDensity: VisualDensity.compact,
                ),
              ],
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              AppSpacing.gapW8,
              FilledButton.icon(
                onPressed: _handleSave,
                icon: const Icon(Icons.check_rounded, size: AppDimensions.iconSmall),
                label: Text(widget.initialTask != null ? AppStrings.actionSave : AppStrings.actionAddTask),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
