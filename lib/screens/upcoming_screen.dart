import 'package:flutter/material.dart';

import '../models/holiday.dart';
import '../models/planner_entry.dart';
import '../models/task.dart';
import '../services/task_service.dart';
import '../widgets/entry_tile.dart';
import '../widgets/status_view.dart';

class UpcomingScreen extends StatelessWidget {
  final TaskService taskService;
  final List<Holiday> holidays;
  final bool holidaysLoading;

  static const int daysAhead = 30;

  const UpcomingScreen({
    super.key,
    required this.taskService,
    required this.holidays,
    required this.holidaysLoading,
  });

  List<PlannerEntry> _buildTimeline(List<Task> tasks) {
    final List<PlannerEntry> entries = [];

    for (final Task task in tasks) {
      if (!task.isDone && task.daysLeft <= daysAhead) {
        entries.add(task);
      }
    }

    for (final Holiday holiday in holidays) {
      if (!holiday.isPast && holiday.daysLeft <= daysAhead) {
        entries.add(holiday);
      }
    }

    entries.sort(PlannerEntry.compareByDate);
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: taskService.watchTasks(),
      builder: (BuildContext context, AsyncSnapshot<List<Task>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StatusView.loading();
        }

        final List<Task> tasks = snapshot.data ?? [];
        final List<PlannerEntry> timeline = _buildTimeline(tasks);

        if (timeline.isEmpty) {
          return StatusView(
            icon: Icons.beach_access,
            message: 'Nothing in the next $daysAhead days',
            details: holidaysLoading
                ? 'Still loading the holiday calendar...'
                : 'Add a task, or enjoy the free time.',
          );
        }

        final int overdue =
            tasks.where((Task task) => task.isOverdue).length;

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: timeline.length + 1,
          itemBuilder: (BuildContext context, int index) {
            if (index == 0) {
              return _Header(count: timeline.length, overdue: overdue);
            }

            final PlannerEntry entry = timeline[index - 1];

            return EntryTile(entry: entry);
          },
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final int count;
  final int overdue;

  const _Header({required this.count, required this.overdue});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.event_note, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count things coming up',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    overdue == 0
                        ? 'Your tasks and the public holidays, together.'
                        : '$overdue task(s) are already late.',
                    style: TextStyle(
                      color: overdue == 0 ? null : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
