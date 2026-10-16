import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/tasks_provider.dart';

class AddTaskBottomSheet extends StatefulWidget {
  final TaskEntity? initialTask;

  const AddTaskBottomSheet({super.key, this.initialTask});

  static Future<void> show(BuildContext context, {TaskEntity? initialTask}) {
    return showModalBottomSheet(
      context: context,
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
  late final TextEditingController _descriptionController;
  DateTime? _selectedDueDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTask?.title ?? '');
    _descriptionController = TextEditingController(text: widget.initialTask?.description ?? '');
    _selectedDueDate = widget.initialTask?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final provider = context.read<TasksProvider>();
    if (widget.initialTask != null) {
      final updated = widget.initialTask!.copyWith(
        title: title,
        description: _descriptionController.text.trim(),
        dueDate: _selectedDueDate,
      );
      provider.updateTask(updated);
    } else {
      provider.addTask(
        title,
        description: _descriptionController.text.trim(),
        dueDate: _selectedDueDate,
      );
    }

    Navigator.of(context).pop();
  }

  Future<void> _pickDueDate() async {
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
              width: 32,
              height: 4,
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
              contentPadding: EdgeInsets.zero,
            ),
            onSubmitted: (_) => _handleSave(),
          ),

          AppSpacing.gapH8,

          // Description field
          TextField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
            minLines: 1,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.taskDescriptionHint,
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.outline,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),

          AppSpacing.gapH12,

          // Actions row (Due Date chip + Add button)
          Row(
            children: [
              FilterChip(
                label: Text(
                  _selectedDueDate != null
                      ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                      : AppStrings.taskDueDate,
                ),
                avatar: Icon(
                  LucideIcons.calendar,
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
                  icon: const Icon(LucideIcons.x, size: AppDimensions.iconSmall),
                  onPressed: () => setState(() => _selectedDueDate = null),
                  visualDensity: VisualDensity.compact,
                ),
              ],
              const Spacer(),
              FilledButton.icon(
                onPressed: _handleSave,
                icon: const Icon(LucideIcons.check, size: AppDimensions.iconSmall),
                label: Text(widget.initialTask != null ? AppStrings.actionSave : AppStrings.actionAddTask),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
