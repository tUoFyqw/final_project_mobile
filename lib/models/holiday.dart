import 'package:flutter/material.dart';

import 'planner_entry.dart';

/// One public holiday downloaded from the Nager.Date API.
///
/// Like [Task] it `extends PlannerEntry`, so the same list widget can show a
/// Task and a Holiday without knowing which one it holds. The difference is
/// where the data comes from: a Task is read from Firestore, a Holiday is
/// read from a JSON response.
class Holiday extends PlannerEntry {
  /// The name in the country's own language, e.g. "Nowruz".
  final String localName;

  /// Two letter code such as "IQ".
  final String countryCode;

  /// true when the holiday applies to the whole country.
  final bool nationwide;

  Holiday({
    required super.id,
    required String name,
    required super.date,
    required this.localName,
    required this.countryCode,
    required this.nationwide,
  }) : super(title: name);

  /// Builds a Holiday from one JSON object of the API response.
  ///
  /// The API returns a JSON array, and `jsonDecode` turns each element into a
  /// `Map<String, dynamic>` — exactly the "List of Map" shape from the lecture.
  ///
  /// Example element:
  /// { "date": "2026-03-21", "localName": "Nowruz", "name": "Nowruz",
  ///   "countryCode": "IQ", "global": true }
  factory Holiday.fromJson(Map<String, dynamic> json) {
    final String rawDate = (json['date'] ?? '') as String;

    return Holiday(
      // The API has no id field, so the date is unique enough to use as one.
      id: rawDate,
      name: (json['name'] ?? 'Holiday') as String,
      date: DateTime.parse(rawDate),
      localName: (json['localName'] ?? '') as String,
      countryCode: (json['countryCode'] ?? '') as String,
      nationwide: (json['global'] ?? true) as bool,
    );
  }

  // ---- POLYMORPHISM: the Holiday version of the abstract members -----------

  @override
  String get subtitle {
    // Show the local name only when it is different from the English name.
    final String scope = nationwide ? 'Public holiday' : 'Regional holiday';
    if (localName.isEmpty || localName == title) return '$scope  •  $relativeDate';
    return '$localName  •  $relativeDate';
  }

  @override
  IconData get icon => Icons.celebration;

  @override
  Color get color => isPast ? Colors.grey : Colors.purple;

  /// True when this holiday falls on the given day. Used by the task editor
  /// to warn the student before they set a deadline on a day off.
  bool fallsOn(DateTime other) {
    return dateOnly(date) == dateOnly(other);
  }
}
