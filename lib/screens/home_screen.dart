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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  final HolidayApi _holidayApi = HolidayApi();

  late final TaskService _taskService = TaskService(_authService.currentUid);

  int _tabIndex = 0;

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

  Future<void> _startUp() async {
    try {
      final Map<String, dynamic> profile = await _taskService.getProfileOnce();
      _countryCode = (profile['countryCode'] ?? 'IQ') as String;
    } catch (e) {
      debugPrint('Could not read profile: $e');
    }
    await _loadHolidays();
  }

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

  Future<void> _changeCountry(String code) async {
    setState(() => _countryCode = code);
    await _taskService.setCountry(code);
    await _loadHolidays();
  }

  Future<void> _changeYear(int year) async {
    setState(() => _year = year);
    await _loadHolidays();
  }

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
