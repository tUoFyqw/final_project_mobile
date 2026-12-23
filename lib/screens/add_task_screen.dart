import 'package:flutter/material.dart';

import '../models/holiday.dart';
import '../models/planner_entry.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class AddTaskScreen extends StatefulWidget {
  final TaskService taskService;

  final List<Holiday> holidays;

  final Task? existingTask;

  const AddTaskScreen({
    super.key,
    required this.taskService,
    required this.holidays,
    this.existingTask,
  });

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  late DateTime _dueDate;
  String _priority = 'medium';
  bool _isSaving = false;
  String _error = '';

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();

    final Task? task = widget.existingTask;

    if (task == null) {
      _dueDate = DateTime.now().add(const Duration(days: 1));
    } else {
      _titleController.text = task.title;
      _subjectController.text = task.subject;
      _notesController.text = task.notes;
      _dueDate = task.dueDate;
      _priority = task.priority;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Holiday? _holidayOnDueDate() {
    for (final Holiday holiday in widget.holidays) {
      if (holiday.fallsOn(_dueDate)) return holiday;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 2),
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _save() async {
    final String title = _titleController.text.trim();

    if (title.isEmpty) {
      setState(() => _error = 'Please give the task a title.');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = '';
    });

    try {
      if (_isEditing) {
        final Task updated = widget.existingTask!.copyWith(
          title: title,
          subject: _subjectController.text.trim(),
          notes: _notesController.text.trim(),
          priority: _priority,
          dueDate: _dueDate,
        );
        await widget.taskService.updateTask(updated);
      } else {
        final Task newTask = Task(
          id: '',
          title: title,
          dueDate: _dueDate,
          subject: _subjectController.text.trim(),
          notes: _notesController.text.trim(),
          priority: _priority,
        );
        await widget.taskService.addTask(newTask);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _error = 'Could not save the task. Check your connection.';
        _isSaving = false;
      });
    }
  }

  Future<void> _delete() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete this task?'),
          content: const Text('This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await widget.taskService.deleteTask(widget.existingTask!.id);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final Holiday? clash = _holidayOnDueDate();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'New task'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _isSaving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Finish the networks report',
                prefixIcon: Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _subjectController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Subject',
                hintText: 'e.g. Mobile Application',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),

            const Text('Priority', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: Task.priorities.map((String value) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(value[0].toUpperCase() + value.substring(1)),
                    selected: _priority == value,
                    onSelected: (bool _) => setState(() => _priority = value),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            const Text('Deadline', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.calendar_month),
                title: Text(_formatDue()),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pickDate,
              ),
            ),

            if (clash != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.purple),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.celebration, color: Colors.purple),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Heads up: that day is a public holiday '
                        '(${clash.title}). You may want an earlier deadline.',
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (_error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(_error, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.save),
                label: Text(_isEditing ? 'Save changes' : 'Add task'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDue() {
    final int days = dateOnly(_dueDate)
        .difference(dateOnly(DateTime.now()))
        .inDays;

    String when;
    if (days == 0) {
      when = 'Today';
    } else if (days == 1) {
      when = 'Tomorrow';
    } else if (days > 1) {
      when = 'In $days days';
    } else {
      when = '${-days} days ago';
    }

    return '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}  ($when)';
  }
}
