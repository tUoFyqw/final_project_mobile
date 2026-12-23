import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';

/// `main` is async because Firebase has to finish starting before the first
/// screen is built. `await` makes runApp wait for it.
Future<void> main() async {
  // Required before using any plugin (Firebase is a plugin) inside main.
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Prints the project id, so you can see the app really reached Firebase.
  debugPrint('Connected to Firebase project: ${Firebase.app().options.projectId}');

  runApp(const StudyPlannerApp());
}

class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

/// Decides which screen the app opens on.
///
/// `authStateChanges()` is a Stream that fires on every sign-in and sign-out,
/// so this StreamBuilder swaps the screen by itself. That is also why the
/// user stays signed in after the app is closed and opened again, and why
/// the login/register screens never need Navigator.push to reach the home
/// screen — they just sign in, and this rebuilds.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authState,
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        // Firebase is still checking the saved session.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // snapshot.data holds the User when signed in, and null when not.
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
