// lib/widgets/task_card.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../screens/add_task_screen.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.showDetailOnTap = false,
  });

  final Task task;
  final bool showDetailOnTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final provider = context.read<TaskProvider>();
    final selectedTask = context.select<TaskProvider, Task?>(
      (p) => p.selectedTask,
    );
    final isSelected = selectedTask?.id == task.id;

    final categoryColor = _categoryColor(task.taskCategory, scheme);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: isSelected ? Border.all(color: scheme.primary, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: task.isCompleted
            ? scheme.surfaceContainerHighest.withValues(alpha: 0.5)
            : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            if (showDetailOnTap) {
              provider.setSelectedTask(task);
            } else {
              _showDetail(context, task);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Checkbox
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: GestureDetector(
                    onTap: () => provider.toggleComplete(task),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: task.isCompleted
                            ? scheme.primary
                            : Colors.transparent,
                        border: Border.all(
                          color: task.isCompleted
                              ? scheme.primary
                              : scheme.outline,
                          width: 2,
                        ),
                      ),
                      child: task.isCompleted
                          ? Icon(Icons.check, size: 14, color: scheme.onPrimary)
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: task.isCompleted
                                        ? scheme.onSurface.withValues(alpha: 0.5)
                                        : scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          // Category chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: categoryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${task.taskCategory.emoji} ${task.taskCategory.label}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: categoryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      if (task.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurface.withValues(alpha: 0.6),
                                    decoration: task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (task.dueDate != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.event_outlined,
                              size: 13,
                              color: _dueDateColor(task.dueDate!, scheme),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('MMM d, yyyy').format(task.dueDate!),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: _dueDateColor(task.dueDate!, scheme),
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // Action buttons
                Column(
                  children: [
                    _ActionIconButton(
                      icon: Icons.edit_outlined,
                      tooltip: 'Edit',
                      onTap: () => _editTask(context, task),
                    ),
                    const SizedBox(height: 4),
                    _ActionIconButton(
                      icon: Icons.delete_outline,
                      tooltip: 'Delete',
                      color: scheme.error,
                      onTap: () => _confirmDelete(context, task),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _editTask(BuildContext context, Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(taskToEdit: task),
      ),
    );
  }

  void _showDetail(BuildContext context, Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TaskDetailSheet(task: task),
    );
  }

  void _confirmDelete(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(task.id);
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _categoryColor(TaskCategory cat, ColorScheme scheme) {
    switch (cat) {
      case TaskCategory.school:
        return Colors.blue;
      case TaskCategory.personal:
        return Colors.green;
      case TaskCategory.work:
        return Colors.orange;
    }
  }

  Color _dueDateColor(DateTime due, ColorScheme scheme) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(due.year, due.month, due.day);
    if (dueDay.isBefore(today)) return scheme.error;
    if (dueDay == today) return Colors.orange;
    return scheme.onSurface.withValues(alpha: 0.5);
  }
}

// ── Small icon button ─────────────────────────────────────────────────────────

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip = '',
    this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon,
              size: 18, color: color ?? scheme.onSurface.withValues(alpha: 0.6)),
        ),
      ),
    );
  }
}

// ── Task Detail Bottom Sheet ──────────────────────────────────────────────────

class TaskDetailSheet extends StatelessWidget {
  const TaskDetailSheet({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(task.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
          const SizedBox(height: 8),
          Row(
            children: [
              Chip(
                label: Text(
                    '${task.taskCategory.emoji} ${task.taskCategory.label}'),
                padding: EdgeInsets.zero,
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  task.isCompleted ? '✅ Completed' : '⏳ Pending',
                ),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          if (task.dueDate != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Due: ${DateFormat('EEEE, MMM d, yyyy').format(task.dueDate!)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Description',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    )),
            const SizedBox(height: 4),
            Text(task.description,
                style: Theme.of(context).textTheme.bodyMedium),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AddTaskScreen(taskToEdit: task),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    context.read<TaskProvider>().toggleComplete(task);
                    Navigator.pop(context);
                  },
                  icon: Icon(task.isCompleted
                      ? Icons.undo
                      : Icons.check_circle_outline),
                  label: Text(task.isCompleted ? 'Mark Pending' : 'Mark Done'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Task Detail Panel (Desktop) ───────────────────────────────────────────────

class TaskDetailPanel extends StatelessWidget {
  const TaskDetailPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final task = context.select<TaskProvider, Task?>((p) => p.selectedTask);
    final scheme = Theme.of(context).colorScheme;

    if (task == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.task_alt_outlined,
                size: 64, color: scheme.onSurface.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Text(
              'Select a task to see details',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.4),
                  ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              Chip(
                label: Text(
                    '${task.taskCategory.emoji} ${task.taskCategory.label}'),
              ),
              Chip(
                label: Text(task.isCompleted ? '✅ Completed' : '⏳ Pending'),
              ),
            ],
          ),
          if (task.dueDate != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.event_outlined, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Due: ${DateFormat('EEEE, MMMM d, yyyy').format(task.dueDate!)}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ],
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text('Description',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    )),
            const SizedBox(height: 6),
            Text(task.description,
                style: Theme.of(context).textTheme.bodyLarge),
          ],
          const SizedBox(height: 24),
          Text(
            'Created: ${DateFormat('MMM d, yyyy – h:mm a').format(task.createdAt)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.4),
                ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AddTaskScreen(taskToEdit: task),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      context.read<TaskProvider>().toggleComplete(task),
                  icon: Icon(task.isCompleted
                      ? Icons.undo
                      : Icons.check_circle_outline),
                  label: Text(task.isCompleted ? 'Mark Pending' : 'Mark Done'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
