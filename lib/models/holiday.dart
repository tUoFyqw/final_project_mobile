import 'package:flutter/material.dart';

import 'planner_entry.dart';

class Holiday extends PlannerEntry {
  final String localName;

  final String countryCode;

  final bool nationwide;

  Holiday({
    required super.id,
    required String name,
    required super.date,
    required this.localName,
    required this.countryCode,
    required this.nationwide,
  }) : super(title: name);

  factory Holiday.fromJson(Map<String, dynamic> json) {
    final String rawDate = (json['date'] ?? '') as String;

    return Holiday(
      id: rawDate,
      name: (json['name'] ?? 'Holiday') as String,
      date: DateTime.parse(rawDate),
      localName: (json['localName'] ?? '') as String,
      countryCode: (json['countryCode'] ?? '') as String,
      nationwide: (json['global'] ?? true) as bool,
    );
  }

  @override
  String get subtitle {
    final String scope = nationwide ? 'Public holiday' : 'Regional holiday';
    if (localName.isEmpty || localName == title) return '$scope  •  $relativeDate';
    return '$localName  •  $relativeDate';
  }

  @override
  IconData get icon => Icons.celebration;

  @override
  Color get color => isPast ? Colors.grey : Colors.purple;

  bool fallsOn(DateTime other) {
    return dateOnly(date) == dateOnly(other);
  }
}
