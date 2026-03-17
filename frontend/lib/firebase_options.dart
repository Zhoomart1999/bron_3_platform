import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    throw UnsupportedError(
      'DefaultFirebaseOptions are not supported for this platform.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDXcsyHleu95-uy8Vzh5dKP1SqAAchduNE',
    appId: '1:203753166345:web:ac9eb94139d7c32d650ad8',
    messagingSenderId: '203753166345',
    projectId: 'reserv-f1254',
    authDomain: 'reserv-f1254.firebaseapp.com',
    storageBucket: 'reserv-f1254.firebasestorage.app',
    measurementId: 'G-NF182ZTSZ8',
  );
}
