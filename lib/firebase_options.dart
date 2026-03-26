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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDd_toxbeYQbees3knkK_1AUqHZuN-wTPM',
    appId: '1:573154019950:web:placeholder',
    messagingSenderId: '573154019950',
    projectId: 'sales-app-ethiopia',
    storageBucket: 'sales-app-ethiopia.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDd_toxbeYQbees3knkK_1AUqHZuN-wTPM',
    appId: '1:573154019950:android:59d135d3219a11038cf47f',
    messagingSenderId: '573154019950',
    projectId: 'sales-app-ethiopia',
    storageBucket: 'sales-app-ethiopia.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDd_toxbeYQbees3knkK_1AUqHZuN-wTPM',
    appId: '1:573154019950:ios:placeholder',
    messagingSenderId: '573154019950',
    projectId: 'sales-app-ethiopia',
    storageBucket: 'sales-app-ethiopia.firebasestorage.app',
  );
}