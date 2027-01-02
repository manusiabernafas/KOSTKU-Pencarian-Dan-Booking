// Generated for Firebase project `kostku-4b330`.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Konfigurasi [FirebaseOptions] untuk aplikasi KostKu (`kostku-4b330`).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions belum dikonfigurasi untuk platform ini.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions tidak mendukung platform ini.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDrtn7E5brZeB8Klp3rU-3s_ZWe1QeVGSY',
    appId: '1:1013330518733:web:ab33998a832f4e75103f84',
    messagingSenderId: '1013330518733',
    projectId: 'kostku-4b330',
    authDomain: 'kostku-4b330.firebaseapp.com',
    storageBucket: 'kostku-4b330.firebasestorage.app',
    measurementId: 'G-FKWVHCXYRV',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCm0OI1XYhBL0HtgpAAhIJIEF6BhT8_eQY',
    appId: '1:1013330518733:android:7f592e81057bd880103f84',
    messagingSenderId: '1013330518733',
    projectId: 'kostku-4b330',
    storageBucket: 'kostku-4b330.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDrtn7E5brZeB8Klp3rU-3s_ZWe1QeVGSY',
    appId: '1:1013330518733:web:ab33998a832f4e75103f84',
    messagingSenderId: '1013330518733',
    projectId: 'kostku-4b330',
    authDomain: 'kostku-4b330.firebaseapp.com',
    storageBucket: 'kostku-4b330.firebasestorage.app',
    measurementId: 'G-FKWVHCXYRV',
  );
}
