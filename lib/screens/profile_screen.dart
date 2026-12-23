import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/task.dart';
import '../services/auth_service.dart';
import '../services/holiday_api.dart';
import '../services/task_service.dart';

/// Account details, task statistics, the country setting and sign out.
class ProfileScreen extends StatefulWidget {
  final AuthService authService;
  final TaskService taskService;
  final String countryCode;

  /// Tells HomeScreen to save the new country and reload the holidays.
  final Future<void> Function(String code) onCountryChanged;

  const ProfileScreen({
    super.key,
    required this.authService,
    required this.taskService,
    required this.countryCode,
    required this.onCountryChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final HolidayApi _holidayApi = HolidayApi();

  /// The dropdown options, downloaded from the second API endpoint.
  List<Country> _countries = [];
  bool _countriesLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    try {
      final List<Country> result = await _holidayApi.fetchCountries();
      if (!mounted) return;
      setState(() {
        _countries = result;
        _countriesLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      // If the list cannot be downloaded the dropdown is simply hidden.
      setState(() => _countriesLoading = false);
    }
  }

  Future<void> _confirmSignOut() async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text('Your tasks stay saved in your account.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );

    if (yes == true) {
      // The StreamBuilder in main.dart sees the sign-out and shows the
      // login screen, so there is nothing to navigate here.
      await widget.authService.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAccountCard(),
        const SizedBox(height: 16),
        _buildStatsCard(),
        const SizedBox(height: 16),
        _buildCountryCard(),
        const SizedBox(height: 24),
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: _confirmSignOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  /// Name and email. The name comes from the Firestore profile document,
  /// the email comes from Firebase Authentication.
  Widget _buildAccountCard() {
    return Card(
      child: StreamBuilder<Map<String, dynamic>>(
        stream: widget.taskService.watchProfile(),
        builder: (BuildContext context, AsyncSnapshot<Map<String, dynamic>> snapshot) {
          final Map<String, dynamic> profile = snapshot.data ?? {};
          final String name = (profile['name'] ?? 'Student') as String;

          return ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 28,
              child: Text(
                // First letter of the name, as a simple avatar.
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: const TextStyle(fontSize: 22),
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(widget.authService.currentEmail),
          );
        },
      ),
    );
  }

  /// Live counts, straight from the same task stream the list uses.
  Widget _buildStatsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<Task>>(
          stream: widget.taskService.watchTasks(),
          builder: (BuildContext context, AsyncSnapshot<List<Task>> snapshot) {
            final List<Task> tasks = snapshot.data ?? [];
            final int done = tasks.where((Task t) => t.isDone).length;
            final int late = tasks.where((Task t) => t.isOverdue).length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your statistics',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                _statRow('Total tasks', tasks.length),
                _statRow('Completed', done),
                _statRow('Still open', tasks.length - done),
                _statRow('Overdue', late),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _statRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// Picks which country's holidays the app downloads. The choice is saved
  /// in Firestore, so it is still there on the next sign-in.
  Widget _buildCountryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Holiday calendar',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
            const Text(
              'Which country the holidays are downloaded for.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 12),

            if (_countriesLoading)
              const Center(child: CircularProgressIndicator())
            else if (_countries.isEmpty)
              Row(
                children: [
                  const Expanded(
                    child: Text('Country list unavailable offline.'),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => _countriesLoading = true);
                      _loadCountries();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _selectedValue(),
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Country',
                  prefixIcon: Icon(Icons.public),
                ),
                items: _countries.map((Country country) {
                  return DropdownMenuItem<String>(
                    value: country.code,
                    child: Text('${country.name}  (${country.code})'),
                  );
                }).toList(),
                onChanged: (String? code) {
                  if (code != null) widget.onCountryChanged(code);
                },
              ),
          ],
        ),
      ),
    );
  }

  /// A DropdownButton crashes if its value is not in the item list, so the
  /// saved code is only used when the API really returned it.
  String? _selectedValue() {
    for (final Country country in _countries) {
      if (country.code == widget.countryCode) return country.code;
    }
    return null;
  }
}
