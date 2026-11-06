import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';

/// Centralized local storage accessor encapsulating GetStorage operations.
///
/// Adheres to Clean Architecture rules: feature modules must never interact
/// directly with [GetStorage] and should instead call [AppMethod].
/// Includes an in-memory fallback for test and headless environments.
abstract final class AppMethod {
  static final Map<String, dynamic> _testStorage = {};
  static GetStorage? _boxInstance;

  static bool get _isTestEnvironment {
    try {
      final binding = WidgetsBinding.instance;
      return binding.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  static T? _read<T>(String key) {
    if (_isTestEnvironment) {
      return _testStorage[key] as T?;
    }
    try {
      _boxInstance ??= GetStorage();
      return _boxInstance!.read<T>(key);
    } catch (_) {
      return _testStorage[key] as T?;
    }
  }

  static Future<void> _write(String key, dynamic value) async {
    if (_isTestEnvironment) {
      _testStorage[key] = value;
      return;
    }
    try {
      _boxInstance ??= GetStorage();
      await _boxInstance!.write(key, value);
    } catch (_) {
      _testStorage[key] = value;
    }
  }

  static Future<void> _remove(String key) async {
    if (_isTestEnvironment) {
      _testStorage.remove(key);
      return;
    }
    try {
      _boxInstance ??= GetStorage();
      await _boxInstance!.remove(key);
    } catch (_) {
      _testStorage.remove(key);
    }
  }

  // Storage Keys
  static const String _keyToken = 'auth_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyUserData = 'user_data';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keySidebarCollapsed = 'sidebar_collapsed';
  static const String _keyUserRole = 'current_user_role';
  static const String _keySavedEmails = 'saved_login_emails';

  // Auth & Token Management
  static String? getUserToken() => _read<String>(_keyToken);
  static Future<void> setUserToken(String token) =>
      _write(_keyToken, token);

  static String? getRefreshToken() => _read<String>(_keyRefreshToken);
  static Future<void> setRefreshToken(String token) =>
      _write(_keyRefreshToken, token);

  static String? getUserId() => _read<String>(_keyUserId);
  static Future<void> setUserId(String id) => _write(_keyUserId, id);

  static String? getUserEmail() => _read<String>(_keyUserEmail);
  static Future<void> setUserEmail(String email) =>
      _write(_keyUserEmail, email);

  static String? getUserName() => _read<String>(_keyUserName);
  static Future<void> setUserName(String name) =>
      _write(_keyUserName, name);

  static Map<String, dynamic>? getUserData() =>
      _read<Map<String, dynamic>>(_keyUserData);
  static Future<void> setUserData(Map<String, dynamic> data) =>
      _write(_keyUserData, data);

  static bool hasToken() {
    final token = getUserToken();
    return token != null && token.isNotEmpty;
  }

  // Saved Emails for Login Suggestions
  static List<String> getSavedEmails() {
    final list = _read<List>(_keySavedEmails);
    if (list == null) return [];
    return list.map((e) => e.toString()).toList();
  }

  static Future<void> saveLoginEmail(String email) async {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    final current = getSavedEmails();
    current.remove(trimmed);
    current.insert(0, trimmed);
    if (current.length > 5) {
      current.removeRange(5, current.length);
    }
    await _write(_keySavedEmails, current);
  }

  static Future<void> removeSavedEmail(String email) async {
    final current = getSavedEmails();
    current.remove(email.trim());
    await _write(_keySavedEmails, current);
  }

  // Theme Settings
  static bool? getDarkMode() => _read<bool>(_keyDarkMode);
  static Future<void> setDarkMode(bool isDark) =>
      _write(_keyDarkMode, isDark);

  // Layout Preferences
  static bool getSidebarCollapsed() =>
      _read<bool>(_keySidebarCollapsed) ?? false;
  static Future<void> setSidebarCollapsed(bool collapsed) =>
      _write(_keySidebarCollapsed, collapsed);

  // User Role (Prototype & RBAC)
  static String getUserRole() => _read<String>(_keyUserRole) ?? 'Admin';
  static Future<void> setUserRole(String role) =>
      _write(_keyUserRole, role);

  // Session Cleanup
  static Future<void> clearSession() async {
    await _remove(_keyToken);
    await _remove(_keyRefreshToken);
    await _remove(_keyUserId);
    await _remove(_keyUserEmail);
    await _remove(_keyUserName);
    await _remove(_keyUserData);
  }
}
