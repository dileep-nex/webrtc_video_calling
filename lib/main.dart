
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:webrtc_video_calling/services/firebase_service.dart';
import 'app/localDB/storage_service.dart';
import 'app/module/auth/controller/auth_controller.dart';
import 'app/module/splash/splash_screen.dart';
import 'app/routes/app_pages.dart';
import 'firebase_option.dart';


void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );
  // Initialize Storage Service
  await StorageService.instance.init();
  // Initialize controllers
  _initializeServices();

  runApp(MyApp());
}

void _initializeServices() {
  Get.put<FirebaseService>(FirebaseService.instance, permanent: true);
  Get.put<StorageService>(StorageService.instance, permanent: true);
  Get.put<AuthController>(AuthController(), permanent: true);
}


class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Video Call App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.poppinsTextTheme(),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: SplashScreen(),
      getPages: AppPages.routes
    );
  }
}






