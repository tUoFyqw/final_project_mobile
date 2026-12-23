import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Everything to do with "who is signed in" lives in this one class.
///
/// ABSTRACTION: the screens call `authService.login(...)`. They never touch
/// FirebaseAuth themselves, so if sign-in ever changed, only this file would
/// change. ENCAPSULATION: `_auth` and `_db` are private.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Fires every time somebody signs in or out.
  /// main.dart listens to this with a StreamBuilder to decide which screen
  /// to show, so the user stays signed in after closing the app.
  Stream<User?> get authState => _auth.authStateChanges();

  /// The signed-in user, or null when nobody is signed in.
  User? get currentUser => _auth.currentUser;

  String get currentUid => _auth.currentUser?.uid ?? '';

  String get currentEmail => _auth.currentUser?.email ?? '';

  /// Creates the account AND the matching profile document in Firestore.
  /// Both have to happen, so they are kept together in one method.
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final String uid = credential.user!.uid;

    // users/{uid} holds the profile. The tasks are a sub-collection of it.
    await _db.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'countryCode': 'IQ', // default country for the holiday API
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Bonus feature from the lecture: "Forgot password?".
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Firebase throws codes like "weak-password". This turns a code into a
  /// sentence the user can actually read.
  String readableError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'The password must be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      default:
        return 'Sign in failed (${error.code}).';
    }
  }
}
