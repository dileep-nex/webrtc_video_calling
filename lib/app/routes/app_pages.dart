
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webrtc_video_calling/app/module/auth/view/login_screen.dart';
import 'package:webrtc_video_calling/app/module/home/view/home_screen.dart';
import 'package:webrtc_video_calling/app/module/splash/splash_screen.dart';
import 'package:webrtc_video_calling/app/module/video_call/view/video_call_screen.dart';

import '../module/auth/binding/auth_binding.dart';
import '../module/auth/view/signup_screen.dart';
import '../module/home/binding/home_binding.dart';
import '../module/video_call/binding/video_calling_binding.dart';

class AppPages {
  AppPages._();

  static const splash = '/splash';
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/home';
  static const videoCalling = '/video_calling';


  static final routes = [
    GetPage(
      name: AppPages.splash,
      page: () => SplashScreen(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 400),
    ),

    GetPage(
      name: AppPages.login,
      page: () =>  LoginScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppPages.signup,
      page: () =>  SignupScreen(),
      binding: AuthBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(
      name: AppPages.home,
      page: () =>  HomeScreen(),
      binding: HomeBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 400),
    ),
    GetPage(

      name: AppPages.videoCalling,
      page: () =>  VideoCallScreen(),
      binding: VideoCallingBinding(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 400),
    ),
   ];
}
