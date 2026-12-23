import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'planner_entry.dart';

/// One study task that the user created. It lives in Firestore under
/// users/{uid}/tasks/{taskId}.
///
/// It `extends PlannerEntry`, so it already owns `id`, `title`, `date`,
/// `daysLeft`, `formattedDate` ... and it only adds what is special about a
/// task: notes, subject, priority and whether it is finished.
class Task extends PlannerEntry {
  /// The three priorities the app allows. Kept as plain text so it can be
  /// written to Firestore directly.
  static const List<String> priorities = ['low', 'medium', 'high'];

  final String subject;
  final String notes;
  final String priority;

  /// ENCAPSULATION: the underscore makes this field private to this file.
  /// Nothing outside can write `task._isDone = true`. The only ways in are
  /// the read-only getter [isDone] and the methods [markDone] / [reopen],
  /// so the rule "a task is either done or not" stays in one place.
  bool _isDone;

  Task({
    required super.id,
    required super.title,
    required DateTime dueDate,
    required this.subject,
    required this.notes,
    required this.priority,
    bool isDone = false,
    // The parameter is public (isDone) while the field is private (_isDone),
    // so callers write Task(isDone: true) and still cannot reach the field
    // afterwards. That is the whole point of the encapsulation here.
    // ignore: prefer_initializing_formals
  })  : _isDone = isDone,
        super(date: dueDate);

  // ---- Encapsulated access to _isDone --------------------------------------

  /// Read-only view of the private field.
  bool get isDone => _isDone;

  void markDone() => _isDone = true;

  void reopen() => _isDone = false;

  /// A nicer name for the inherited `date` when we are talking about a task.
  DateTime get dueDate => date;

  /// Late only counts if the task is still unfinished.
  bool get isOverdue => !_isDone && isPast;

  // ---- POLYMORPHISM: our own version of the three abstract members ---------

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

  /// Colour that belongs to the priority only (used by the priority chip).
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

  /// "High", "Medium", "Low"
  String get priorityLabel {
    return priority[0].toUpperCase() + priority.substring(1);
  }

  // ---- Converting between a Task object and Firestore ----------------------

  /// Builds a Task from one Firestore document.
  /// A named constructor keeps all the reading rules in one place.
  factory Task.fromFirestore(String id, Map<String, dynamic> data) {
    // Firestore gives dates back as a Timestamp, not a DateTime.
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

  /// Turns this object into the Map that Firestore stores.
  /// The document id is NOT inside the map: Firestore keeps it separately.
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

  /// Returns a copy with some fields changed. Used by the edit screen,
  /// because `title`, `subject` ... are final and cannot be reassigned.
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
