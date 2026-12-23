// PLACEHOLDER FILE — replace it by running:
//
//     flutterfire configure --project=<your-firebase-project-id>
//
// That command talks to your own Firebase project and overwrites this file
// with the real app ids and keys for Android and iOS. The project will not
// connect to Firebase until you do that. See the README, step 3.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'Firebase is not configured yet.\n'
          'Run "flutterfire configure" in the project folder to generate '
          'lib/firebase_options.dart, then run the app again.',
        );
      default:
        throw UnsupportedError(
          'This app is built for Android and iOS only.',
        );
    }
  }
}
