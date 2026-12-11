// File generated for the `production` flavor.
// Android values match firebase/production/google-services.json (`com.yakku.app`).
// iOS still has placeholders for apiKey and appId.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

abstract final class DefaultFirebaseOptionsProduction {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptionsProduction have not been configured for web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptionsProduction are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAiFI2z9C4uuW1_q0ikoHJrnnN2UtbECtg',
    appId: '1:792841260501:android:d034159277cb04784b415c',
    messagingSenderId: '792841260501',
    projectId: 'yakku-badc2',
    storageBucket: 'yakku-badc2.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: '1:REPLACE_ME:ios:REPLACE_ME',
    messagingSenderId: '792841260501',
    projectId: 'yakku-badc2',
    storageBucket: 'yakku-badc2.firebasestorage.app',
    iosBundleId: 'com.yakku.app',
  );
}
