// Firebase config for project hotel-reservation-app-a450f, taken from
// google-services.json. These identifiers are not secret: access is
// controlled by Firebase Authentication and the Firestore Rules.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return android;
    }
    throw UnsupportedError('This app is configured for Android only.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC5egGh53AQoEfrWdnppQYq9kY7p6VHuV0',
    appId: '1:1065659179474:android:c0c5bdae2899b39810680b',
    messagingSenderId: '1065659179474',
    projectId: 'hotel-reservation-app-a450f',
    storageBucket: 'hotel-reservation-app-a450f.firebasestorage.app',
  );
}
