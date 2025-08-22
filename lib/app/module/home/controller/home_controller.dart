import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webrtc_video_calling/app/routes/app_pages.dart';

import '../../../../services/firebase_service.dart';
import '../../auth/controller/auth_controller.dart';

class HomeController extends GetxController {
  // Text editing controllers for input fields
  final TextEditingController roomNameController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final AuthController authController = Get.find<AuthController>();

  // Form key for validation
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Loading state
  final RxBool isJoining = false.obs;

  @override
  void onInit() {
    super.onInit();
    userNameController.text = 'User_${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
  }

  // Validate and start video call
  void gotoVideoCalling() {
    if (formKey.currentState!.validate()) {
      isJoining.value = true;
      // Add a small delay to show loading state
        Get.toNamed(
          AppPages.videoCalling,
          arguments: {
            'roomName': roomNameController.text.trim(),
            'roomCreator':authController.user?.displayName,
          },
        );
        isJoining.value = false;
    }
    roomNameController.clear();
  }

  void joinRoom({required String roomId}) {

      Get.toNamed(
        AppPages.videoCalling,
        arguments: {
          'roomName': roomId,
        },
      );

  }

  Stream<QuerySnapshot> get callHistoryStream {
    final FirebaseService _firebaseService = FirebaseService.instance;
    return _firebaseService.getCallHistory();
  }
  // Logout function
  void logoutButton() {
    Get.dialog(
      AlertDialog(
        title: Text('Confirm Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              final AuthController authController = Get.find();
              authController.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Validate room name
  String? validateRoomName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a room name';
    }
    if (value.trim().length < 3) {
      return 'Room name must be at least 3 characters';
    }
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(value.trim())) {
      return 'Room name can only contain letters, numbers, _ and -';
    }
    return null;
  }

  // Validate username
  String? validateUserName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (value.trim().length > 20) {
      return 'Name must be less than 20 characters';
    }
    return null;
  }

  @override
  void onClose() {
    roomNameController.dispose();
    userNameController.dispose();
    super.onClose();
  }
}