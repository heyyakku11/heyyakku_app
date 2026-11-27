// File generated for the `staging` flavor.
// Replace with real FlutterFire / Firebase console values for `com.yakku.app.staging`.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

abstract final class DefaultFirebaseOptionsStaging {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptionsStaging have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptionsStaging are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBM32d5iIaaY9zIjRm7YBLq7LZUXU-a6AI',
    appId: '1:166258458722:android:d52aeb4501448b3ed1913b',
    messagingSenderId: '166258458722',
    projectId: 'yakku-staging',
    storageBucket: 'yakku-staging.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:REPLACE_ME:ios:REPLACE_ME',
    messagingSenderId: '166258458722',
    projectId: 'yakku-staging',
    storageBucket: 'yakku-staging.firebasestorage.app',
    iosBundleId: 'com.yakku.app.staging',
  );
}
