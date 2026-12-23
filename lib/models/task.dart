import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'planner_entry.dart';

class Task extends PlannerEntry {
  static const List<String> priorities = ['low', 'medium', 'high'];

  final String subject;
  final String notes;
  final String priority;

  bool _isDone;

  Task({
    required super.id,
    required super.title,
    required DateTime dueDate,
    required this.subject,
    required this.notes,
    required this.priority,
    bool isDone = false,
  })  : _isDone = isDone,
        super(date: dueDate);

  bool get isDone => _isDone;

  void markDone() => _isDone = true;

  void reopen() => _isDone = false;

  DateTime get dueDate => date;

  bool get isOverdue => !_isDone && isPast;

  @override
  String get subtitle {
    final String where = subject.isEmpty ? 'No subject' : subject;
    if (_isDone) return '$where  •  Done';
    if (isOverdue) return '$where  •  Late by ${-daysLeft} days';
    return '$where  •  $relativeDate';
  }

  @override
  IconData get icon {
    return _isDone ? Icons.check_circle : Icons.radio_button_unchecked;
  }

  @override
  Color get color {
    if (_isDone) return Colors.green;
    if (isOverdue) return Colors.red;
    return priorityColor;
  }

  Color get priorityColor {
    switch (priority) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  String get priorityLabel {
    return priority[0].toUpperCase() + priority.substring(1);
  }

  factory Task.fromFirestore(String id, Map<String, dynamic> data) {
    final Timestamp? stamp = data['dueDate'] as Timestamp?;

    return Task(
      id: id,
      title: (data['title'] ?? '') as String,
      dueDate: stamp == null ? DateTime.now() : stamp.toDate(),
      subject: (data['subject'] ?? '') as String,
      notes: (data['notes'] ?? '') as String,
      priority: (data['priority'] ?? 'medium') as String,
      isDone: (data['isDone'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'dueDate': Timestamp.fromDate(dueDate),
      'subject': subject,
      'notes': notes,
      'priority': priority,
      'isDone': _isDone,
    };
  }

  Task copyWith({
    String? title,
    DateTime? dueDate,
    String? subject,
    String? notes,
    String? priority,
    bool? isDone,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      subject: subject ?? this.subject,
      notes: notes ?? this.notes,
      priority: priority ?? this.priority,
      isDone: isDone ?? _isDone,
    );
  }
}
