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
  late final TextEditingController _newSubtaskController;
  late final FocusNode _titleFocusNode;
  late final FocusNode _newSubtaskFocusNode;
  DateTime? _selectedDueDate;
  final List<String> _subtasks = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTask?.title ?? '');
    _newSubtaskController = TextEditingController();
    _titleFocusNode = FocusNode();
    _newSubtaskFocusNode = FocusNode();

    if (widget.initialTask != null && widget.initialTask!.hasSubtasks) {
      _subtasks.addAll(widget.initialTask!.subtasks.map((s) => s.title));
    } else if (widget.initialTask?.description.isNotEmpty == true) {
      final lines = widget.initialTask!.description.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty);
      _subtasks.addAll(lines);
    }

    _selectedDueDate = widget.initialTask?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _newSubtaskController.dispose();
    _titleFocusNode.dispose();
    _newSubtaskFocusNode.dispose();
    super.dispose();
  }

  void _addSubtask() {
    final text = _newSubtaskController.text.trim();
    if (text.isEmpty) return;

    AppHaptics.lightImpact();
    setState(() {
      _subtasks.add(text);
      _newSubtaskController.clear();
    });
    _newSubtaskFocusNode.requestFocus();
  }

  void _onSubtaskSubmitted(String value) {
    final text = value.trim();
    if (text.isNotEmpty) {
      _addSubtask();
    } else if (_titleController.text.trim().isNotEmpty) {
      _handleSave();
    }
  }

  void _removeSubtask(int index) {
    AppHaptics.selectionClick();
    setState(() {
      _subtasks.removeAt(index);
    });
  }

  void _handleSave() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    AppHaptics.lightImpact();

    // Include any trailing text currently in the subtask field
    final pendingSubtask = _newSubtaskController.text.trim();
    final allSubtaskTitles = List<String>.from(_subtasks);
    if (pendingSubtask.isNotEmpty) {
      allSubtaskTitles.add(pendingSubtask);
    }

    final List<SubTaskEntity> subtasks = [];
    final existingSubtasks = widget.initialTask?.subtasks ?? const [];

    for (int i = 0; i < allSubtaskTitles.length; i++) {
      final line = allSubtaskTitles[i];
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
        description: allSubtaskTitles.isNotEmpty ? allSubtaskTitles.join('\n') : '',
        dueDate: _selectedDueDate,
        subtasks: subtasks,
      );
      provider.updateTask(updated);
    } else {
      provider.addTask(
        title,
        description: allSubtaskTitles.isNotEmpty ? allSubtaskTitles.join('\n') : '',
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
        top: AppSpacing.space3,
        bottom: AppSpacing.space4 + viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle grabber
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

              // 1. Task Title Row with Task Icon on the left & zero border
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.radio_button_unchecked_rounded,
                    size: 22.0,
                    color: colorScheme.primary,
                  ),
                  AppSpacing.gapW12,
                  Expanded(
                    child: TextField(
                      focusNode: _titleFocusNode,
                      controller: _titleController,
                      scrollPhysics: const NeverScrollableScrollPhysics(),
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: AppStrings.taskTitleHint,
                        hintStyle: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.outline,
                        ),
                        filled: false,
                        fillColor: Colors.transparent,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                      ),
                      onSubmitted: (_) {
                        _newSubtaskFocusNode.requestFocus();
                      },
                    ),
                  ),
                ],
              ),

              AppSpacing.gapH8,

              // 2. Visually rendered Subtasks with smooth individual entrance transitions
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < _subtasks.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(left: 34.0, bottom: 6.0),
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('subtask_${_subtasks[i]}_$i'),
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        tween: Tween<double>(begin: 0.0, end: 1.0),
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, (1.0 - value) * 8),
                              child: child,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.6),
                            borderRadius: AppRadius.radiusSm,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_box_outline_blank_rounded,
                                size: 16.0,
                                color: colorScheme.outline,
                              ),
                              AppSpacing.gapW8,
                              Expanded(
                                child: Text(
                                  _subtasks[i],
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, size: 14.0),
                                tooltip: 'Remove subtask',
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                onPressed: () => _removeSubtask(i),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // 3. New Subtask Input Line with zero border
              Padding(
                padding: const EdgeInsets.only(left: 34.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_rounded,
                      size: 18.0,
                      color: colorScheme.outline,
                    ),
                    AppSpacing.gapW8,
                    Expanded(
                      child: TextField(
                        focusNode: _newSubtaskFocusNode,
                        controller: _newSubtaskController,
                        scrollPhysics: const NeverScrollableScrollPhysics(),
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: _subtasks.isEmpty
                              ? 'Add subtask (press Enter)'
                              : 'Add another subtask...',
                          hintStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.outline,
                          ),
                          filled: false,
                          fillColor: Colors.transparent,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                        ),
                        onSubmitted: _onSubtaskSubmitted,
                      ),
                    ),
                  ],
                ),
              ),

              AppSpacing.gapH20,

              // 4. Actions row (Due Date chip + Cancel/Save buttons)
              Row(
                children: [
                  if (_selectedDueDate != null)
                    InputChip(
                      avatar: Icon(
                        Icons.calendar_today_outlined,
                        size: AppDimensions.iconSmall * 0.8,
                        color: colorScheme.primary,
                      ),
                      label: Text(
                        '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onDeleted: () {
                        AppHaptics.selectionClick();
                        setState(() => _selectedDueDate = null);
                      },
                      deleteIcon: const Icon(Icons.close_rounded, size: 14.0),
                      onPressed: _pickDueDate,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.radiusFull,
                      ),
                    )
                  else
                    ActionChip(
                      avatar: Icon(
                        Icons.calendar_today_outlined,
                        size: AppDimensions.iconSmall * 0.8,
                        color: colorScheme.outline,
                      ),
                      label: const Text(AppStrings.taskDueDate),
                      onPressed: _pickDueDate,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.radiusFull,
                      ),
                    ),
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
        ),
      ),
    );
  }
}
