import 'package:flutter/material.dart';

import '../models/holiday.dart';
import '../widgets/entry_tile.dart';
import '../widgets/status_view.dart';

/// Shows the public holidays that came back from the API.
///
/// This screen owns no data of its own. Everything is passed in by
/// HomeScreen, and every button calls back up to HomeScreen. That keeps one
/// copy of the holiday list in the whole app.
class HolidaysScreen extends StatelessWidget {
  final List<Holiday> holidays;
  final bool isLoading;
  final String error;
  final int year;
  final String countryCode;

  /// Called when the user taps the year arrows.
  final Future<void> Function(int year) onYearChanged;

  /// Called by the "Try again" button.
  final Future<void> Function() onRetry;

  const HolidaysScreen({
    super.key,
    required this.holidays,
    required this.isLoading,
    required this.error,
    required this.year,
    required this.countryCode,
    required this.onYearChanged,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildYearBar(context),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildYearBar(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: isLoading ? null : () => onYearChanged(year - 1),
            ),
            Column(
              children: [
                Text(
                  '$year',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Country: $countryCode',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: isLoading ? null : () => onYearChanged(year + 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const StatusView.loading();
    }

    if (error.isNotEmpty) {
      return StatusView(
        icon: Icons.wifi_off,
        message: 'Could not load the holidays',
        details: error,
        onRetry: onRetry,
      );
    }

    if (holidays.isEmpty) {
      return StatusView(
        icon: Icons.event_busy,
        message: 'No holidays found',
        details: 'The API returned nothing for $countryCode in $year.',
        onRetry: onRetry,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: holidays.length,
      itemBuilder: (BuildContext context, int index) {
        final Holiday holiday = holidays[index];

        return EntryTile(
          entry: holiday,
          // Past holidays are shown faded so the next one stands out.
          strikeThrough: holiday.isPast,
          trailing: holiday.isPast
              ? const Text('Passed', style: TextStyle(color: Colors.grey))
              : Text(
                  holiday.isToday ? 'Today' : '${holiday.daysLeft}d',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
        );
      },
    );
  }
}
