import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase project "optsam-fundus" (Android app com.optsam.fundus).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Optsam Fundus Firebase is set up for Android.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Optsam Fundus Firebase is set up for Android.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDwq1vfdfKYBK8lAlgYjyWbRCEbaWyVblo',
    appId: '1:602514693648:android:2f7e8ac6de7d9cb7347495',
    messagingSenderId: '602514693648',
    projectId: 'optsam-fundus',
    storageBucket: 'optsam-fundus.firebasestorage.app',
  );
}
