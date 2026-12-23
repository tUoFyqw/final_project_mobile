import 'package:flutter/material.dart';

import '../models/planner_entry.dart';

/// One row of the planner.
///
/// This is where polymorphism pays off. The widget only knows it holds a
/// [PlannerEntry]. It never asks "is this a Task or a Holiday?" — it just
/// reads `entry.icon`, `entry.color`, `entry.title` and `entry.subtitle`,
/// and Dart calls the version that belongs to the real object.
///
/// That is why the same tile is used on the Upcoming screen, the Tasks
/// screen and the Holidays screen.
class EntryTile extends StatelessWidget {
  final PlannerEntry entry;

  /// Put at the end of the row: a checkbox on the Tasks screen, a day
  /// counter on the Holidays screen, or nothing at all.
  final Widget? trailing;

  final VoidCallback? onTap;

  /// Draws a line through the title (used for finished tasks).
  final bool strikeThrough;

  const EntryTile({
    super.key,
    required this.entry,
    this.trailing,
    this.onTap,
    this.strikeThrough = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          // withValues replaces the old withOpacity in current Flutter.
          backgroundColor: entry.color.withValues(alpha: 0.15),
          child: Icon(entry.icon, color: entry.color),
        ),
        title: Text(
          entry.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: strikeThrough ? TextDecoration.lineThrough : null,
            color: strikeThrough ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(entry.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              entry.formattedDate,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: trailing,
      ),
    );
  }
}
