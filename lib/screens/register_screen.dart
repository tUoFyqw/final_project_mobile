import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';

/// Create-account screen. Very close to LoginScreen, but it also asks for a
/// name and a password confirmation, and it writes the profile document.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _isLoading = false;
  String _error = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Returns an error message, or an empty string when everything is fine.
  /// Keeping the rules in their own function keeps _register() short.
  String _validate() {
    if (_nameController.text.trim().isEmpty) return 'Please enter your name.';
    if (_emailController.text.trim().isEmpty) return 'Please enter your email.';
    if (!_emailController.text.contains('@')) return 'That email looks wrong.';
    if (_passwordController.text.length < 6) {
      return 'The password must be at least 6 characters.';
    }
    if (_passwordController.text != _confirmController.text) {
      return 'The two passwords are not the same.';
    }
    return '';
  }

  Future<void> _register() async {
    final String problem = _validate();
    if (problem.isNotEmpty) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      await _authService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Creating the account also signs the user in, so the StreamBuilder in
      // main.dart will show HomeScreen. Popping removes this screen from the
      // stack so the back button cannot return to it.
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      setState(() => _error = _authService.readableError(e));
    } on FirebaseException catch (e) {
      // The account itself was created, but writing the profile document
      // failed. The usual cause is that the Firestore security rules have
      // not been published yet, so say that instead of blaming the account.
      setState(() {
        _error = e.code == 'permission-denied'
            ? 'Account created, but the database refused the profile write.\n'
                'Publish firestore.rules in the Firebase console.'
            : 'Database error: ${e.code}';
      });
    } catch (e) {
      setState(() => _error = 'Could not create the account.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                helperText: 'At least 6 characters',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),

            if (_error.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(_error, style: const TextStyle(color: Colors.red)),
            ],

            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create account'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
