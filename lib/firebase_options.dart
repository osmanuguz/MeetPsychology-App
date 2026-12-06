import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCCTFjLZbFugDK3NZ-aL0XNFwjGwjENNog',
    appId: '1:1002599979494:web:08b52b0f28da9f34cf9e27',
    messagingSenderId: '1002599979494',
    projectId: 'meetpsychology-dd7bf',
    authDomain: 'meetpsychology-dd7bf.firebaseapp.com',
    storageBucket: 'meetpsychology-dd7bf.firebasestorage.app',
  );

  // Android / iOS buildlerinde `flutterfire configure` çalıştırılırsa platform appId'leri otomatik güncellenir;
  // şimdilik aynı Firebase projesiyle (meetpsychology-dd7bf) doğrudan çalışır.
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCCTFjLZbFugDK3NZ-aL0XNFwjGwjENNog',
    appId: '1:1002599979494:web:08b52b0f28da9f34cf9e27',
    messagingSenderId: '1002599979494',
    projectId: 'meetpsychology-dd7bf',
    storageBucket: 'meetpsychology-dd7bf.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCCTFjLZbFugDK3NZ-aL0XNFwjGwjENNog',
    appId: '1:1002599979494:web:08b52b0f28da9f34cf9e27',
    messagingSenderId: '1002599979494',
    projectId: 'meetpsychology-dd7bf',
    storageBucket: 'meetpsychology-dd7bf.firebasestorage.app',
    iosBundleId: 'com.meetpsychology.meetpsychologyApp',
  );
}
