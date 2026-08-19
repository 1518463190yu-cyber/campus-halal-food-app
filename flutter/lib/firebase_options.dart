/// firebase_options.dart
/// Firebase configuration options for different platforms.
/// Replace the placeholder values with your actual Firebase project configuration.
/// Generate this file using: `flutterfire configure`

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  // Web configuration
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyYOUR_WEB_API_KEY',
    appId: '1:123456789012:web:abcdef123456',
    messagingSenderId: '123456789012',
    projectId: 'campus-halal-food',
    authDomain: 'campus-halal-food.firebaseapp.com',
    storageBucket: 'campus-halal-food.appspot.com',
  );

  // Android configuration
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyYOUR_ANDROID_API_KEY',
    appId: '1:123456789012:android:abcdef123456',
    messagingSenderId: '123456789012',
    projectId: 'campus-halal-food',
    storageBucket: 'campus-halal-food.appspot.com',
  );

  // iOS configuration
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyYOUR_IOS_API_KEY',
    appId: '1:123456789012:ios:abcdef123456',
    messagingSenderId: '123456789012',
    projectId: 'campus-halal-food',
    storageBucket: 'campus-halal-food.appspot.com',
    iosBundleId: 'com.campus.halalfood',
  );

  // macOS configuration
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyYOUR_MACOS_API_KEY',
    appId: '1:123456789012:macos:abcdef123456',
    messagingSenderId: '123456789012',
    projectId: 'campus-halal-food',
    storageBucket: 'campus-halal-food.appspot.com',
    iosBundleId: 'com.campus.halalfood',
  );
}
