// Tests for the model layer.
//
// These run with `flutter test` and need no Firebase and no internet,
// because they only build objects and check what the getters return.

import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/models/holiday.dart';
import 'package:study_planner/models/planner_entry.dart';
import 'package:study_planner/models/task.dart';

void main() {
  group('Task', () {
    test('a new task starts unfinished', () {
      final Task task = Task(
        id: '1',
        title: 'Read chapter 3',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        subject: 'Mobile Application',
        notes: '',
        priority: 'medium',
      );

      expect(task.isDone, false);
      expect(task.isOverdue, false);
      expect(task.daysLeft, 2);
    });

    test('markDone and reopen change the private field', () {
      final Task task = Task(
        id: '1',
        title: 'Lab report',
        dueDate: DateTime.now(),
        subject: 'Networks',
        notes: '',
        priority: 'high',
      );

      task.markDone();
      expect(task.isDone, true);

      task.reopen();
      expect(task.isDone, false);
    });

    test('a past deadline is overdue only while the task is unfinished', () {
      final Task task = Task(
        id: '1',
        title: 'Old homework',
        dueDate: DateTime.now().subtract(const Duration(days: 3)),
        subject: 'Maths',
        notes: '',
        priority: 'low',
      );

      expect(task.isOverdue, true);

      task.markDone();
      expect(task.isOverdue, false);
    });

    test('toMap keeps every field the app writes to Firestore', () {
      final Task task = Task(
        id: 'abc',
        title: 'Essay',
        dueDate: DateTime(2026, 5, 1),
        subject: 'English',
        notes: 'two pages',
        priority: 'high',
      );

      final Map<String, dynamic> map = task.toMap();

      expect(map['title'], 'Essay');
      expect(map['subject'], 'English');
      expect(map['notes'], 'two pages');
      expect(map['priority'], 'high');
      expect(map['isDone'], false);
      // The id is not inside the map: Firestore stores it as the document id.
      expect(map.containsKey('id'), false);
    });
  });

  group('Holiday', () {
    test('fromJson reads one element of the API response', () {
      final Holiday holiday = Holiday.fromJson({
        'date': '2026-03-21',
        'localName': 'Nowruz',
        'name': 'Nowruz',
        'countryCode': 'IQ',
        'global': true,
      });

      expect(holiday.title, 'Nowruz');
      expect(holiday.countryCode, 'IQ');
      expect(holiday.nationwide, true);
      expect(holiday.date, DateTime(2026, 3, 21));
    });

    test('fallsOn ignores the time of day', () {
      final Holiday holiday = Holiday.fromJson({
        'date': '2026-01-01',
        'localName': "New Year's Day",
        'name': "New Year's Day",
        'countryCode': 'IQ',
        'global': true,
      });

      expect(holiday.fallsOn(DateTime(2026, 1, 1, 18, 30)), true);
      expect(holiday.fallsOn(DateTime(2026, 1, 2)), false);
    });
  });

  group('PlannerEntry (polymorphism)', () {
    test('a mixed list sorts and reports by date', () {
      final Task task = Task(
        id: '1',
        title: 'Quiz',
        dueDate: DateTime(2026, 3, 25),
        subject: 'Mobile Application',
        notes: '',
        priority: 'high',
      );

      final Holiday holiday = Holiday.fromJson({
        'date': '2026-03-21',
        'localName': 'Nowruz',
        'name': 'Nowruz',
        'countryCode': 'IQ',
        'global': true,
      });

      // Both objects are stored as the parent type.
      final List<PlannerEntry> entries = [task, holiday];
      entries.sort(PlannerEntry.compareByDate);

      expect(entries.first.title, 'Nowruz');
      expect(entries.last.title, 'Quiz');

      // Same call, different result: each class gives its own icon.
      expect(entries.first.icon == entries.last.icon, false);
    });
  });
}
