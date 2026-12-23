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
    apiKey: 'AIzaSyAziYPM9kolalb2P6Xk5hedqlV66V5mGIQ',
    appId: '1:1076116674682:web:815011306f0bc6739b43c3',
    messagingSenderId: '1076116674682',
    projectId: 'mobileproject-d1b46',
    authDomain: 'mobileproject-d1b46.firebaseapp.com',
    storageBucket: 'mobileproject-d1b46.firebasestorage.app',
  );
}
