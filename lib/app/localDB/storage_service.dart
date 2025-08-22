
import 'dart:convert';
import 'package:get_storage/get_storage.dart';

import '../models/user_model.dart';

class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();

  StorageService._();

  late GetStorage _box;

  // Storage Keys
  static const String _keyUser = 'current_user';
  static const String _keyIsFirstTime = 'is_first_time';
  static const String _keyRememberMe = 'remember_me';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyLanguage = 'language';
  static const String _keyNotificationSettings = 'notification_settings';

  // Initialize storage
  Future<void> init() async {
    await GetStorage.init();
    _box = GetStorage();
  }

  // User related storage
  void saveUser(UserModel user) {
    _box.write(_keyUser, user.toMap());
  }

  UserModel? getUser() {
    final userData = _box.read(_keyUser);
    if (userData != null) {
      return UserModel.fromMap(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  void removeUser() {
    _box.remove(_keyUser);
  }

  bool get hasUser => _box.hasData(_keyUser);

  // App Settings
  void setFirstTime(bool isFirstTime) {
    _box.write(_keyIsFirstTime, isFirstTime);
  }

  bool get isFirstTime => _box.read(_keyIsFirstTime) ?? true;

  void setRememberMe(bool remember) {
    _box.write(_keyRememberMe, remember);
  }

  bool get rememberMe => _box.read(_keyRememberMe) ?? false;

  void setThemeMode(String mode) {
    _box.write(_keyThemeMode, mode);
  }

  String get themeMode => _box.read(_keyThemeMode) ?? 'system';

  void setLanguage(String language) {
    _box.write(_keyLanguage, language);
  }

  String get language => _box.read(_keyLanguage) ?? 'en';

  // Notification settings
  void setNotificationSettings(Map<String, bool> settings) {
    _box.write(_keyNotificationSettings, settings);
  }

  Map<String, bool> get notificationSettings {
    final settings = _box.read(_keyNotificationSettings);
    if (settings != null) {
      return Map<String, bool>.from(settings);
    }
    return {
      'push_notifications': true,
      'email_notifications': true,
      'call_notifications': true,
    };
  }

  // Generic storage methods
  void write(String key, dynamic value) {
    _box.write(key, value);
  }

  T? read<T>(String key) {
    return _box.read<T>(key);
  }

  void remove(String key) {
    _box.remove(key);
  }

  bool hasData(String key) {
    return _box.hasData(key);
  }

  // Clear all data
  void clearAll() {
    _box.erase();
  }

  // Clear user session data only
  void clearUserSession() {
    removeUser();
    setRememberMe(false);
  }

  // Get storage info
  Map<String, dynamic> getStorageInfo() {
    return {
      'has_user': hasUser,
      'is_first_time': isFirstTime,
      'remember_me': rememberMe,
      'theme_mode': themeMode,
      'language': language,
      'total_keys': _box.getKeys().length,
    };
  }
}