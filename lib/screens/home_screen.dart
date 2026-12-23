import 'package:flutter/material.dart';

import '../models/holiday.dart';
import '../services/auth_service.dart';
import '../services/holiday_api.dart';
import '../services/task_service.dart';
import 'add_task_screen.dart';
import 'holidays_screen.dart';
import 'profile_screen.dart';
import 'tasks_screen.dart';
import 'upcoming_screen.dart';

/// The shell of the signed-in app: an AppBar, a body that changes with the
/// bottom bar, and a floating button for adding a task.
///
/// The holiday list is downloaded HERE, once, and handed down to the screens
/// that need it (Upcoming, Holidays, Add task). Keeping shared data in the
/// parent is called "lifting state up": without it, three screens would each
/// call the API separately and could disagree with each other.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final HolidayApi _holidayApi = HolidayApi();

  /// Built once, because it needs the uid of the signed-in user.
  late final TaskService _taskService = TaskService(_authService.currentUid);

  /// Which bottom tab is selected: 0 Upcoming, 1 Tasks, 2 Holidays, 3 Profile.
  int _tabIndex = 0;

  // ---- Shared holiday state ------------------------------------------------
  String _countryCode = 'IQ';
  int _year = DateTime.now().year;
  List<Holiday> _holidays = [];
  bool _holidaysLoading = true;
  String _holidayError = '';

  @override
  void initState() {
    super.initState();
    _startUp();
  }

  /// Reads the saved country from Firestore, then downloads its holidays.
  Future<void> _startUp() async {
    try {
      final Map<String, dynamic> profile = await _taskService.getProfileOnce();
      // An account made before this field existed falls back to 'IQ'.
      _countryCode = (profile['countryCode'] ?? 'IQ') as String;
    } catch (e) {
      // A profile read failure is not fatal: carry on with the default.
      debugPrint('Could not read profile: $e');
    }
    await _loadHolidays();
  }

  /// Calls the API and puts the result (or the error) into the state.
  Future<void> _loadHolidays() async {
    setState(() {
      _holidaysLoading = true;
      _holidayError = '';
    });

    try {
      final List<Holiday> result =
          await _holidayApi.fetchHolidays(_year, _countryCode);

      if (!mounted) return;
      setState(() {
        _holidays = result;
        _holidaysLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _holidays = [];
        _holidayError = e.toString().replaceFirst('Exception: ', '');
        _holidaysLoading = false;
      });
    }
  }

  /// Called by the Profile screen when the user picks another country.
  Future<void> _changeCountry(String code) async {
    setState(() => _countryCode = code);
    await _taskService.setCountry(code);
    await _loadHolidays();
  }

  /// Called by the Holidays screen when the user taps the year arrows.
  Future<void> _changeYear(int year) async {
    setState(() => _year = year);
    await _loadHolidays();
  }

  /// Opens the add/edit screen. Passing the holidays lets that screen warn
  /// the user when a deadline lands on a day off.
  void _openAddTask() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTaskScreen(
          taskService: _taskService,
          holidays: _holidays,
        ),
      ),
    );
  }

  /// Returns the widget for the selected tab.
  Widget _currentPage() {
    switch (_tabIndex) {
      case 0:
        return UpcomingScreen(
          taskService: _taskService,
          holidays: _holidays,
          holidaysLoading: _holidaysLoading,
        );
      case 1:
        return TasksScreen(
          taskService: _taskService,
          holidays: _holidays,
        );
      case 2:
        return HolidaysScreen(
          holidays: _holidays,
          isLoading: _holidaysLoading,
          error: _holidayError,
          year: _year,
          countryCode: _countryCode,
          onYearChanged: _changeYear,
          onRetry: _loadHolidays,
        );
      default:
        return ProfileScreen(
          authService: _authService,
          taskService: _taskService,
          countryCode: _countryCode,
          onCountryChanged: _changeCountry,
        );
    }
  }

  String _currentTitle() {
    const List<String> titles = ['Upcoming', 'My tasks', 'Holidays', 'Profile'];
    return titles[_tabIndex];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTitle()),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SafeArea(child: _currentPage()),

      // The add button only makes sense on the two task tabs.
      floatingActionButton: _tabIndex <= 1
          ? FloatingActionButton.extended(
              onPressed: _openAddTask,
              icon: const Icon(Icons.add),
              label: const Text('Task'),
            )
          : null,

      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (int index) {
          setState(() => _tabIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Upcoming',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.celebration_outlined),
            selectedIcon: Icon(Icons.celebration),
            label: 'Holidays',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
