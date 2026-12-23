import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Removes the time part of a date so two dates can be compared day by day.
/// Without this, 2026-03-21 09:00 and 2026-03-21 18:00 would look different.
DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

/// The base class of everything that can appear in the planner.
///
/// It is declared `abstract`, which means you can never write
/// `PlannerEntry(...)` directly. You can only create one of its children:
/// a [Task] (stored in Firestore) or a [Holiday] (downloaded from the API).
///
/// ABSTRACTION  : it describes *what* a planner entry is (a title on a date)
///                without saying where the data came from.
/// INHERITANCE  : Task and Holiday use `extends` to reuse everything below.
/// POLYMORPHISM : `subtitle`, `icon` and `color` have no body here. Every
///                child gives its own version, so the UI can just write
///                `entry.icon` and get the right icon for the right object.
abstract class PlannerEntry {
  /// The document id in Firestore, or the date string for a holiday.
  final String id;

  /// The text shown as the main line in the list.
  final String title;

  /// The day this entry belongs to.
  final DateTime date;

  PlannerEntry({required this.id, required this.title, required this.date});

  // ---- Abstract members: each subclass MUST implement these ----------------

  /// The small second line shown under the title.
  String get subtitle;

  /// The icon shown at the start of the list tile.
  IconData get icon;

  /// The colour used for the icon and the date badge.
  Color get color;

  // ---- Shared members: written once, inherited by every subclass -----------

  /// How many days from today until this entry. Negative means it is past.
  int get daysLeft {
    return dateOnly(date).difference(dateOnly(DateTime.now())).inDays;
  }

  bool get isToday => daysLeft == 0;

  bool get isPast => daysLeft < 0;

  /// "Mon, 21 Mar 2026"
  String get formattedDate => DateFormat('EEE, d MMM yyyy').format(date);

  /// A short human sentence such as "Today", "Tomorrow", "In 5 days".
  String get relativeDate {
    if (daysLeft == 0) return 'Today';
    if (daysLeft == 1) return 'Tomorrow';
    if (daysLeft == -1) return 'Yesterday';
    if (daysLeft > 1) return 'In $daysLeft days';
    return '${-daysLeft} days ago';
  }

  /// Used to sort a mixed list of tasks and holidays by date.
  static int compareByDate(PlannerEntry a, PlannerEntry b) {
    return a.date.compareTo(b.date);
  }
}
