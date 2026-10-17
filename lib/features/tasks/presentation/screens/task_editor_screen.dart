import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../notes/presentation/widgets/confirmation_dialog.dart';
import '../../domain/entities/task_entity.dart';
import '../providers/tasks_provider.dart';

class TaskEditorScreen extends StatefulWidget {
  final TaskEntity? initialTask;

  const TaskEditorScreen({super.key, this.initialTask});

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _newSubtaskController;
  late final FocusNode _titleFocusNode;
  late final FocusNode _newSubtaskFocusNode;

  late bool _isDone;
  late bool _isArchived;
  DateTime? _selectedDueDate;
  final List<SubTaskEntity> _subtasks = [];
  bool _hasModified = false;
  bool get _isNew => widget.initialTask == null;

  @override
  void initState() {
    super.initState();
    final task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(text: task?.description ?? '');
    _newSubtaskController = TextEditingController();
    _titleFocusNode = FocusNode();
    _newSubtaskFocusNode = FocusNode();

    _isDone = task?.isDone ?? false;
    _isArchived = task?.isArchived ?? false;
    _selectedDueDate = task?.dueDate;

    if (task != null && task.hasSubtasks) {
      _subtasks.addAll(task.subtasks);
    }

    _titleController.addListener(() {
      _hasModified = true;
    });

    _descriptionController.addListener(() {
      _hasModified = true;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _newSubtaskController.dispose();
    _titleFocusNode.dispose();
    _newSubtaskFocusNode.dispose();
    super.dispose();
  }

  Future<void> _handleSaveAndExit() async {
    final title = _titleController.text.trim();
    final pendingSubtask = _newSubtaskController.text.trim();

    final allSubtasks = List<SubTaskEntity>.from(_subtasks);
    if (pendingSubtask.isNotEmpty) {
      allSubtasks.add(
        SubTaskEntity(
          id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
          title: pendingSubtask,
          isDone: false,
        ),
      );
    }

    final description = _descriptionController.text.trim();

    if (title.isNotEmpty && _hasModified) {
      final provider = context.read<TasksProvider>();
      if (_isNew) {
        await provider.addTask(
          title,
          description: description,
          dueDate: _selectedDueDate,
          subtasks: allSubtasks,
        );
      } else {
        final updated = widget.initialTask!.copyWith(
          title: title,
          description: description,
          isDone: _isDone,
          isArchived: _isArchived,
          dueDate: _selectedDueDate,
          subtasks: allSubtasks,
          completedAt: _isDone ? (widget.initialTask!.completedAt ?? DateTime.now()) : null,
        );
        await provider.updateTask(updated);
      }
    }

    if (mounted) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      } else {
        try {
          context.pop();
        } catch (_) {}
      }
    }
  }

  Future<void> _handleDelete() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: AppStrings.dialogDeleteTaskTitle,
      message: AppStrings.dialogDeleteTaskMessage,
      confirmLabel: AppStrings.actionDelete,
      isDestructive: true,
    );

    if (confirmed && mounted) {
      if (!_isNew) {
        await context.read<TasksProvider>().deleteTask(widget.initialTask!.id);
      }
      if (mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        } else {
          try {
            context.pop();
          } catch (_) {}
        }
      }
    }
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
        _hasModified = true;
      });
      AppHaptics.selectionClick();
    }
  }

  void _addSubtask() {
    final text = _newSubtaskController.text.trim();
    if (text.isEmpty) return;

    AppHaptics.lightImpact();
    setState(() {
      _subtasks.add(
        SubTaskEntity(
          id: 'sub_${DateTime.now().microsecondsSinceEpoch}_${_subtasks.length}',
          title: text,
          isDone: false,
        ),
      );
      _newSubtaskController.clear();
      _hasModified = true;
    });
    _newSubtaskFocusNode.requestFocus();
  }

  void _removeSubtask(int index) {
    AppHaptics.selectionClick();
    setState(() {
      _subtasks.removeAt(index);
      _hasModified = true;
    });
  }

  void _toggleSubtaskDone(int index) {
    AppHaptics.selectionClick();
    setState(() {
      final s = _subtasks[index];
      _subtasks[index] = s.copyWith(isDone: !s.isDone);
      _hasModified = true;
    });
  }

  void _editSubtaskTitle(int index, String newTitle) {
    _subtasks[index] = _subtasks[index].copyWith(title: newTitle);
    _hasModified = true;
  }

  String _formatDueDate(DateTime date) {
    return DateFormat('EEE, MMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleSaveAndExit();
      },
      child: Scaffold(
        backgroundColor: colorScheme.surface,
        appBar: AppBar(
          backgroundColor: colorScheme.surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: AppDimensions.iconStandard),
            tooltip: AppStrings.tooltipBack,
            onPressed: _handleSaveAndExit,
          ),
          actions: [
            // Due date shortcut button
            IconButton(
              icon: Icon(
                _selectedDueDate != null
                    ? Icons.event_available_rounded
                    : Icons.calendar_today_outlined,
                size: AppDimensions.iconStandard,
                color: _selectedDueDate != null ? colorScheme.primary : colorScheme.onSurfaceVariant,
              ),
              tooltip: AppStrings.taskDueDate,
              onPressed: _pickDueDate,
            ),
            // Archive / Unarchive toggle
            IconButton(
              icon: Icon(
                _isArchived ? Icons.unarchive_outlined : Icons.archive_outlined,
                size: AppDimensions.iconStandard,
                color: _isArchived ? colorScheme.primary : colorScheme.onSurfaceVariant,
              ),
              tooltip: _isArchived ? AppStrings.actionUnarchive : AppStrings.actionArchive,
              onPressed: () {
                AppHaptics.lightImpact();
                setState(() {
                  _isArchived = !_isArchived;
                  _hasModified = true;
                });
              },
            ),
            // More menu (Delete option for existing tasks)
            if (!_isNew)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: AppDimensions.iconStandard),
                tooltip: AppStrings.tooltipMore,
                shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
                onSelected: (value) {
                  if (value == 'delete') {
                    _handleDelete();
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: AppDimensions.iconSmall,
                          color: colorScheme.error,
                        ),
                        AppSpacing.gapW12,
                        Text(
                          AppStrings.actionDelete,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            AppSpacing.gapW8,
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: AppSpacing.paddingEditor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Task Title Row with completion toggle checkbox on the left
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: IconButton(
                        icon: Icon(
                          _isDone
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 26.0,
                          color: _isDone ? colorScheme.primary : colorScheme.outline,
                        ),
                        tooltip: _isDone ? 'Mark as incomplete' : 'Mark as completed',
                        onPressed: () {
                          AppHaptics.lightImpact();
                          setState(() {
                            _isDone = !_isDone;
                            _hasModified = true;
                          });
                        },
                      ),
                    ),
                    AppSpacing.gapW8,
                    Expanded(
                      child: TextField(
                        controller: _titleController,
                        focusNode: _titleFocusNode,
                        scrollPhysics: const NeverScrollableScrollPhysics(),
                        autofocus: _isNew,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _isDone ? colorScheme.outline : colorScheme.onSurface,
                          decoration: _isDone ? TextDecoration.lineThrough : null,
                        ),
                        decoration: InputDecoration(
                          hintText: AppStrings.taskTitleHint,
                          hintStyle: theme.textTheme.headlineSmall?.copyWith(
                            color: colorScheme.outline,
                            fontWeight: FontWeight.bold,
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                        ),
                        maxLines: null,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        onSubmitted: (_) {
                          _newSubtaskFocusNode.requestFocus();
                        },
                      ),
                    ),
                  ],
                ),

                AppSpacing.gapH8,

                // 2. Metadata / Badges Row (Due date chip + Subtask count badge)
                Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (_selectedDueDate != null)
                      InputChip(
                        avatar: Icon(
                          Icons.calendar_today_rounded,
                          size: 16.0,
                          color: colorScheme.primary,
                        ),
                        label: Text(
                          _formatDueDate(_selectedDueDate!),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onDeleted: () {
                          AppHaptics.selectionClick();
                          setState(() {
                            _selectedDueDate = null;
                            _hasModified = true;
                          });
                        },
                        deleteIcon: const Icon(Icons.close_rounded, size: 14.0),
                        onPressed: _pickDueDate,
                        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
                      )
                    else
                      ActionChip(
                        avatar: Icon(
                          Icons.calendar_today_outlined,
                          size: 16.0,
                          color: colorScheme.outline,
                        ),
                        label: const Text('Add due date'),
                        onPressed: _pickDueDate,
                        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusFull),
                      ),
                    if (_subtasks.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: AppRadius.radiusFull,
                        ),
                        child: Text(
                          '${_subtasks.where((s) => s.isDone).length}/${_subtasks.length} subtasks done',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),

                AppSpacing.gapH24,

                // 3. Subtasks Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtasks',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    if (_subtasks.isNotEmpty)
                      Text(
                        '${(_subtasks.where((s) => s.isDone).length / _subtasks.length * 100).round()}% completed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                  ],
                ),

                AppSpacing.gapH12,

                // 4. List of visually rendered Subtasks with smooth transitions
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < _subtasks.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey('subtask_${_subtasks[i].id}_$i'),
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
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLow,
                              borderRadius: AppRadius.radiusCard,
                              border: Border.all(
                                color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                                width: AppDimensions.strokeThin,
                              ),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    _subtasks[i].isDone
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    size: 20.0,
                                    color: _subtasks[i].isDone
                                        ? colorScheme.primary
                                        : colorScheme.outline,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                  onPressed: () => _toggleSubtaskDone(i),
                                ),
                                AppSpacing.gapW8,
                                Expanded(
                                  child: TextFormField(
                                    initialValue: _subtasks[i].title,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: _subtasks[i].isDone
                                          ? colorScheme.outline
                                          : colorScheme.onSurface,
                                      decoration: _subtasks[i].isDone
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                    decoration: const InputDecoration(
                                      filled: false,
                                      border: InputBorder.none,
                                      enabledBorder: InputBorder.none,
                                      focusedBorder: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(vertical: 8.0),
                                      isDense: true,
                                    ),
                                    onChanged: (text) => _editSubtaskTitle(i, text),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, size: 16.0),
                                  tooltip: 'Remove subtask',
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                  onPressed: () => _removeSubtask(i),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                // 5. Add New Subtask Input Line with Enter-to-Add capability
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                    borderRadius: AppRadius.radiusCard,
                    border: Border.all(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                      width: AppDimensions.strokeThin,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_rounded,
                        size: 20.0,
                        color: colorScheme.primary,
                      ),
                      AppSpacing.gapW8,
                      Expanded(
                        child: TextField(
                          focusNode: _newSubtaskFocusNode,
                          controller: _newSubtaskController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                          decoration: InputDecoration(
                            hintText: _subtasks.isEmpty
                                ? 'Add a subtask (press Enter)'
                                : 'Add another subtask (press Enter)...',
                            hintStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.outline,
                            ),
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8.0),
                            isDense: true,
                          ),
                          onSubmitted: (_) => _addSubtask(),
                        ),
                      ),
                    ],
                  ),
                ),

                AppSpacing.gapH24,

                // 6. Description / Notes Section
                Text(
                  'Details / Notes',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.outline,
                  ),
                ),
                AppSpacing.gapH8,
                TextField(
                  controller: _descriptionController,
                  scrollPhysics: const NeverScrollableScrollPhysics(),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                    height: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.taskDescriptionHint,
                    hintStyle: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.outline,
                      height: 1.5,
                    ),
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                ),

                const SizedBox(height: 180),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
