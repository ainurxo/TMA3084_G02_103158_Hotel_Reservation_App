import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not configured for this app');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('This platform is not configured for this app');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAUzFhxzdfhpoJWKSdypiPy5JAgSQuJm7M',
    appId: '1:129150479224:android:1936c094e4431a1404768d',
    messagingSenderId: '129150479224',
    projectId: 'hotel-reservation-app-ca6d9',
    authDomain: 'hotel-reservation-app-ca6d9.firebaseapp.com',
    storageBucket: 'hotel-reservation-app-ca6d9.firebasestorage.app',
  );
}
