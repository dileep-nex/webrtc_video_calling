import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webrtc_video_calling/app/routes/app_pages.dart';

import '../../../../services/firebase_service.dart';
import '../../../localDB/storage_service.dart';
import '../../../models/user_model.dart';

class AuthController extends GetxController {
  // Services
  final FirebaseService _firebaseService = FirebaseService.instance;
  final StorageService _storageService = StorageService.instance;

  // Reactive variables
  late Rx<User?> _user;
  final isLoading = false.obs;
  final rememberMe = false.obs;
  final Rx<UserModel?> currentUserModel = Rx<UserModel?>(null);

  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final displayNameController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void onReady() {
    super.onReady();
    _initializeAuth();
  }

  void _initializeAuth() {
    _user = Rx<User?>(_firebaseService.currentUser);
    _user.bindStream(_firebaseService.userChanges);
    ever(_user, _handleAuthStateChange);

    // Load remember me preference
    rememberMe.value = _storageService.rememberMe;

    // Load saved user if remember me is enabled
    if (rememberMe.value) {
      currentUserModel.value = _storageService.getUser();
    }
  }

  void _handleAuthStateChange(User? user) async {
    if (user == null) {
      // User logged out
      currentUserModel.value = null;
      if (!rememberMe.value) {
        _storageService.clearUserSession();
      }
      Get.offAllNamed(AppPages.login);
    } else {
      // User logged in
      await _loadUserData(user);
      Get.offAllNamed(AppPages.home);
    }
  }

  Future<void> _loadUserData(User user) async {
    try {
      // Get user document from Firestore
      UserModel? userModel = await _firebaseService.getUserDocument(user.uid);

      if (userModel == null) {
        // Create user document if it doesn't exist (for existing users)
        userModel = UserModel.fromFirebaseUser(user, displayNameController.text);
        await _firebaseService.createUserDocument(userModel);
      }

      currentUserModel.value = userModel;

      // Save to local storage if remember me is enabled
      if (rememberMe.value) {
        _storageService.saveUser(userModel);
      }
    } catch (e) {
      print('Error loading user data: $e');
      // Fallback: create model from Firebase user
      currentUserModel.value = UserModel.fromFirebaseUser(user, displayNameController.text);
    }
  }

  // Register method
  void register() async {
    if (!_validateRegistrationForm()) return;

    try {
      isLoading.value = true;

      // Create user with Firebase Auth
      final userCredential = await _firebaseService.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
        displayName: displayNameController.text.trim()
      );


      if (userCredential.user != null) {
        // Create user model
        final userModel = UserModel.fromFirebaseUser(userCredential.user!, displayNameController.text);
        // Save to Firestore
        await _firebaseService.createUserDocument(userModel);

        // Save to local storage if remember me is enabled
        if (rememberMe.value) {
          _storageService.saveUser(userModel);
          _storageService.setRememberMe(true);
        }

        _showSuccessSnackbar('Account created successfully!');
        clearControllers();
      }
    } on FirebaseAuthException catch (e) {
      _showErrorSnackbar(_firebaseService.getFirebaseErrorMessage(e));
    } catch (e) {
      _showErrorSnackbar('Registration failed: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Login method
  void login() async {
    if (!_validateLoginForm()) return;

    try {
      isLoading.value = true;

      final userCredential = await _firebaseService.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (userCredential.user != null) {
        // Save remember me preference
        _storageService.setRememberMe(rememberMe.value);

        _showSuccessSnackbar('Login successful!');
        clearControllers();
      }
    } on FirebaseAuthException catch (e) {
      _showErrorSnackbar(_firebaseService.getFirebaseErrorMessage(e));
    } catch (e) {
      _showErrorSnackbar('Login failed: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Logout method
  void logout() async {
    try {
      await _firebaseService.signOut();
      _storageService.clearUserSession();
      currentUserModel.value = null;
    } catch (e) {
      _showErrorSnackbar('Logout failed: ${e.toString()}');
    }
  }

  // Password reset
  void resetPassword() async {
    if (emailController.text.trim().isEmpty) {
      _showErrorSnackbar('Please enter your email address');
      return;
    }

    try {
      isLoading.value = true;
      await _firebaseService.sendPasswordResetEmail(emailController.text.trim());
      _showSuccessSnackbar('Password reset email sent!');
    } on FirebaseAuthException catch (e) {
      _showErrorSnackbar(_firebaseService.getFirebaseErrorMessage(e));
    } catch (e) {
      _showErrorSnackbar('Failed to send reset email: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Update user profile
  Future<void> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    final user = _firebaseService.currentUser;
    if (user == null) return;

    try {
      isLoading.value = true;

      // Update Firebase Auth profile
      if (displayName != null) {
        await user.updateDisplayName(displayName);
      }
      if (photoUrl != null) {
        await user.updatePhotoURL(photoUrl);
      }
      await user.reload();

      // Update Firestore document
      final updateData = <String, dynamic>{};
      if (displayName != null) updateData['displayName'] = displayName;
      if (photoUrl != null) updateData['photoUrl'] = photoUrl;

      if (updateData.isNotEmpty) {
        await _firebaseService.updateUserDocument(user.uid, updateData);
      }

      // Update local model
      if (currentUserModel.value != null) {
        currentUserModel.value = currentUserModel.value!.copyWith(
          displayName: displayName ?? currentUserModel.value!.displayName,
          photoUrl: photoUrl ?? currentUserModel.value!.photoUrl,
        );

        // Update local storage
        if (rememberMe.value) {
          _storageService.saveUser(currentUserModel.value!);
        }
      }

      _showSuccessSnackbar('Profile updated successfully!');
    } catch (e) {
      _showErrorSnackbar('Failed to update profile: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // Form validation methods
  bool _validateRegistrationForm() {
    if (emailController.text.trim().isEmpty) {
      _showErrorSnackbar('Please enter your email');
      return false;
    }
    if (passwordController.text.length < 6) {
      _showErrorSnackbar('Password must be at least 6 characters');
      return false;
    }
    if (passwordController.text != confirmPasswordController.text) {
      _showErrorSnackbar('Passwords do not match');
      return false;
    }
    return true;
  }

  bool _validateLoginForm() {
    if (emailController.text.trim().isEmpty) {
      _showErrorSnackbar('Please enter your email');
      return false;
    }
    if (passwordController.text.isEmpty) {
      _showErrorSnackbar('Please enter your password');
      return false;
    }
    return true;
  }

  // Helper methods
  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 3),
    );
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: Duration(seconds: 4),
    );
  }

  void clearControllers() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    displayNameController.clear();
  }

  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
    _storageService.setRememberMe(rememberMe.value);
  }

  // Getters
  bool get isLoggedIn => _user.value != null;
  User? get firebaseUser => _user.value;
  UserModel? get user => currentUserModel.value;
  String get userDisplayName => user?.displayName ?? user?.email ?? 'User';

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    displayNameController.dispose();
    super.onClose();
  }
}