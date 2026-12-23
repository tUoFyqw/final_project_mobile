import 'package:flutter/material.dart';

import '../models/planner_entry.dart';

class EntryTile extends StatelessWidget {
  final PlannerEntry entry;

  final Widget? trailing;

  final VoidCallback? onTap;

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
