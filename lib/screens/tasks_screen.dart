import 'package:flutter/material.dart';

import '../models/holiday.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/entry_tile.dart';
import '../widgets/status_view.dart';
import 'add_task_screen.dart';

/// The full task list with a progress summary and a filter.
class TasksScreen extends StatefulWidget {
  final TaskService taskService;
  final List<Holiday> holidays;

  const TasksScreen({
    super.key,
    required this.taskService,
    required this.holidays,
  });

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  /// 'all', 'pending' or 'done'. Only this screen cares about it, so it is
  /// kept here and not in HomeScreen.
  String _filter = 'all';

  /// Applies the selected filter to the list that came from Firestore.
  List<Task> _applyFilter(List<Task> tasks) {
    if (_filter == 'pending') {
      return tasks.where((task) => !task.isDone).toList();
    }
    if (_filter == 'done') {
      return tasks.where((task) => task.isDone).toList();
    }
    return tasks;
  }

  void _openEditor(Task task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(
          taskService: widget.taskService,
          holidays: widget.holidays,
          existingTask: task, // not null => the screen works in edit mode
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // StreamBuilder rebuilds this part every time the tasks change in
    // Firestore, on this phone or on any other device of the same account.
    return StreamBuilder<List<Task>>(
      stream: widget.taskService.watchTasks(),
      builder: (BuildContext context, AsyncSnapshot<List<Task>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StatusView.loading();
        }

        if (snapshot.hasError) {
          return StatusView(
            icon: Icons.cloud_off,
            message: 'Could not read your tasks',
            details: '${snapshot.error}',
          );
        }

        final List<Task> allTasks = snapshot.data ?? [];

        if (allTasks.isEmpty) {
          return const StatusView(
            icon: Icons.note_add_outlined,
            message: 'No tasks yet',
            details: 'Tap the + Task button to add your first one.',
          );
        }

        final List<Task> shown = _applyFilter(allTasks);

        return Column(
          children: [
            _ProgressCard(tasks: allTasks),
            _buildFilterRow(),
            Expanded(
              child: shown.isEmpty
                  ? const StatusView(
                      icon: Icons.filter_alt_off,
                      message: 'Nothing matches this filter',
                    )
                  : ListView.builder(
                      // Leaves room under the last card for the FAB.
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: shown.length,
                      itemBuilder: (BuildContext context, int index) {
                        final Task task = shown[index];

                        return EntryTile(
                          entry: task,
                          strikeThrough: task.isDone,
                          onTap: () => _openEditor(task),
                          trailing: Checkbox(
                            value: task.isDone,
                            onChanged: (bool? value) {
                              // Writing to Firestore is enough: the stream
                              // above delivers the new list and the UI
                              // redraws. No setState needed here.
                              widget.taskService.setDone(
                                task.id,
                                value ?? false,
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          _filterChip('All', 'all'),
          const SizedBox(width: 8),
          _filterChip('Pending', 'pending'),
          const SizedBox(width: 8),
          _filterChip('Done', 'done'),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == value,
      onSelected: (bool _) => setState(() => _filter = value),
    );
  }
}

/// The summary card at the top of the task list.
///
/// It is a separate StatelessWidget because it only needs the list handed to
/// it; splitting it out keeps the build method of TasksScreen readable.
class _ProgressCard extends StatelessWidget {
  final List<Task> tasks;

  const _ProgressCard({required this.tasks});

  @override
  Widget build(BuildContext context) {
    final int total = tasks.length;
    final int done = tasks.where((task) => task.isDone).length;
    final int overdue = tasks.where((task) => task.isOverdue).length;
    final int dueToday =
        tasks.where((task) => !task.isDone && task.isToday).length;

    // Guard against dividing by zero when there are no tasks.
    final double progress = total == 0 ? 0 : done / total;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progress',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text('$done of $total done'),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _Counter(
                  label: 'Due today',
                  count: dueToday,
                  color: Colors.orange,
                ),
                const SizedBox(width: 12),
                _Counter(label: 'Overdue', count: overdue, color: Colors.red),
                const SizedBox(width: 12),
                _Counter(
                  label: 'Left',
                  count: total - done,
                  color: Colors.indigo,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One small number + label pair inside the progress card.
class _Counter extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _Counter({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Expanded shares the row width equally between the three counters and
    // prevents the overflow stripes when a label is long.
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
