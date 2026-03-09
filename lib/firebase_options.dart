import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    // Windows için web yapılandırmasını kullanıyoruz
    return web;
  }

  static const FirebaseOptions web = FirebaseOptions(
      apiKey: "AIzaSyDwoBEyhTjJIUCtLhXzL_MeItohSqv22Us",
      authDomain: "ofisline.firebaseapp.com",
      projectId: "ofisline",
      storageBucket: "ofisline.firebasestorage.app",
      messagingSenderId: "886932259282",
      appId: "1:886932259282:web:e619663264a82ad5aa480b",
      measurementId: "G-4PS9FTWS64"
  );
}