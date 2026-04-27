// lib/screens/add_task_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.taskToEdit});

  final Task? taskToEdit;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  late String _selectedCategory;
  DateTime? _selectedDueDate;
  bool _isLoading = false;

  bool get _isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    final task = widget.taskToEdit;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descController = TextEditingController(text: task?.description ?? '');
    _selectedCategory = task?.category ?? TaskCategory.personal.name;
    _selectedDueDate = task?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDueDate = picked);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final provider = context.read<TaskProvider>();

    try {
      if (_isEditing) {
        final updated = widget.taskToEdit!.copyWith(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _selectedCategory,
          dueDate: _selectedDueDate,
          clearDueDate: _selectedDueDate == null,
        );
        await provider.updateTask(updated);
      } else {
        await provider.addTask(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          category: _selectedCategory,
          dueDate: _selectedDueDate,
        );
      }

      if (mounted) {
        if (_isEditing) {
          Navigator.of(context).pop();
        } else {
          _titleController.clear();
          _descController.clear();
          setState(() {
            _selectedDueDate = null;
            _selectedCategory = TaskCategory.personal.name;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task added successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final form = Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          // Title
          TextFormField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Task title *',
              prefixIcon: Icon(Icons.title_rounded),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Title is required' : null,
          ),
          const SizedBox(height: 16),

          // Description
          TextFormField(
            controller: _descController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              prefixIcon: Padding(
                padding: EdgeInsets.only(bottom: 40),
                child: Icon(Icons.notes_rounded),
              ),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),

          // Category
          Text(
            'Category',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            children: TaskCategory.values.map((cat) {
              final selected = _selectedCategory == cat.name;
              return ChoiceChip(
                avatar: Text(cat.emoji, style: const TextStyle(fontSize: 16)),
                label: Text(cat.label),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = cat.name),
                selectedColor: scheme.primaryContainer,
                labelStyle: TextStyle(
                  color:
                      selected ? scheme.onPrimaryContainer : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Due Date
          Text(
            'Due Date',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickDueDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.event_rounded,
                    color: _selectedDueDate != null
                        ? scheme.primary
                        : scheme.onSurface.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _selectedDueDate != null
                        ? DateFormat('EEE, MMM d, yyyy')
                            .format(_selectedDueDate!)
                        : 'Select due date (optional)',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: _selectedDueDate != null
                              ? scheme.onSurface
                              : scheme.onSurface.withValues(alpha: 0.5),
                        ),
                  ),
                  const Spacer(),
                  if (_selectedDueDate != null)
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      iconSize: 18,
                      onPressed: () => setState(() => _selectedDueDate = null),
                      tooltip: 'Clear date',
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Submit button
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _isLoading ? null : _submitForm,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
              label: Text(
                _isEditing ? 'Save Changes' : 'Add Task',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );

    // When opened via push (edit mode), wrap in its own Scaffold
    if (_isEditing) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Edit Task',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: form,
      );
    }

    // When used as a tab page (add mode), use Scaffold with AppBar
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Task',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: form,
    );
  }
}
