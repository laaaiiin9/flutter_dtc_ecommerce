// Auto-generated Firebase configuration options.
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyArUJ0UawN1_HVFbFysCTXT_Fnohhck3_M',
    appId: '1:998701269196:web:4301c566921d509acc8269',
    messagingSenderId: '998701269196',
    projectId: 'home-ease-326a1',
    authDomain: 'home-ease-326a1.firebaseapp.com',
    storageBucket: 'home-ease-326a1.firebasestorage.app',
    measurementId: 'G-KVCPE5N61D',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDJQBg3zDFVWSAoLdzxxm7vUW8EA0ZsW_A',
    appId: '1:998701269196:android:ac21128056d98557cc8269',
    messagingSenderId: '998701269196',
    projectId: 'home-ease-326a1',
    storageBucket: 'home-ease-326a1.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDrQYt0AW9uZwrCiIHBp9Mfpg99EOs_exg',
    appId: '1:998701269196:ios:201b727e5ceeda58cc8269',
    messagingSenderId: '998701269196',
    projectId: 'home-ease-326a1',
    storageBucket: 'home-ease-326a1.firebasestorage.app',
    iosBundleId: 'com.example.app',
  );
}
