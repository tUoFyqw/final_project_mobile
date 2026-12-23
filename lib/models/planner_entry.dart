import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

DateTime dateOnly(DateTime value) {
  return DateTime(value.year, value.month, value.day);
}

abstract class PlannerEntry {
  final String id;

  final String title;

  final DateTime date;

  PlannerEntry({required this.id, required this.title, required this.date});

  String get subtitle;

  IconData get icon;

  Color get color;

  int get daysLeft {
    return dateOnly(date).difference(dateOnly(DateTime.now())).inDays;
  }

  bool get isToday => daysLeft == 0;

  bool get isPast => daysLeft < 0;

  String get formattedDate => DateFormat('EEE, d MMM yyyy').format(date);

  String get relativeDate {
    if (daysLeft == 0) return 'Today';
    if (daysLeft == 1) return 'Tomorrow';
    if (daysLeft == -1) return 'Yesterday';
    if (daysLeft > 1) return 'In $daysLeft days';
    return '${-daysLeft} days ago';
  }

  static int compareByDate(PlannerEntry a, PlannerEntry b) {
    return a.date.compareTo(b.date);
  }
}
