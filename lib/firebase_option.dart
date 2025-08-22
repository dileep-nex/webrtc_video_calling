import 'package:firebase_core/firebase_core.dart';
import 'dart:io' show Platform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (Platform.isAndroid) {
      return android;
    } else if (Platform.isIOS) {
      return ios;
    } else {
      throw UnsupportedError(
        'DefaultFirebaseOptions are not supported for this platform.',
      );
    }
  }

  // ✅ Android values from google-services.json
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyC6O5WnAaB24x0L02pgQ87ZumGesF1AThM",
    appId: "1:26250111102:android:0fc7f8d2cef3aa900e102f",
    messagingSenderId: "26250111102",
    projectId: "webrtc-video-calling-948b7",
    storageBucket: "webrtc-video-calling-948b7.firebasestorage.app",
  );

  // // ✅ iOS values (you’ll get them from GoogleService-Info.plist)
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: "AIzap7g",
    appId: "1:54c0cf3e",
    messagingSenderId: "548707",
    projectId: "neugin",
    storageBucket: "nepp",
    iosClientId: "5487om",
    iosBundleId: "comxample", // change to your iOS bundle id
    databaseURL: "htto.com",
  );
}
