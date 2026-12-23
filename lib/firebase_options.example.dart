// Template. Copy this file to lib/firebase_options.dart and replace the
// placeholder values with the ones from your own Firebase project:
//
//   Firebase console -> Project settings -> Your apps -> Web app -> Config
//
// Or let the tooling write the real file for you:
//
//   flutterfire configure --project=<your-project-id>
//
// lib/firebase_options.dart is listed in .gitignore, so it is never committed.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Firebase is not configured for this platform yet.\n'
          'Run "flutterfire configure" to add Android and iOS, or run the '
          'app in a browser with: flutter run -d chrome',
        );
      default:
        throw UnsupportedError(
          'This app supports the web, Android and iOS only.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
    storageBucket: 'YOUR_PROJECT_ID.firebasestorage.app',
  );
}
