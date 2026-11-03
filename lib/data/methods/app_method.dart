import 'package:get_storage/get_storage.dart';

/// Centralized local storage accessor encapsulating GetStorage operations.
///
/// Adheres to Clean Architecture rules: feature modules must never interact
/// directly with [GetStorage] and should instead call [AppMethod].
abstract final class AppMethod {
  static final GetStorage _box = GetStorage();

  // Storage Keys
  static const String _keyToken = 'auth_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyDarkMode = 'is_dark_mode';
  static const String _keySidebarCollapsed = 'sidebar_collapsed';
  static const String _keyUserRole = 'current_user_role';

  // Auth & Token Management
  static String? getUserToken() => _box.read<String>(_keyToken);
  static Future<void> setUserToken(String token) =>
      _box.write(_keyToken, token);

  static String? getRefreshToken() => _box.read<String>(_keyRefreshToken);
  static Future<void> setRefreshToken(String token) =>
      _box.write(_keyRefreshToken, token);

  static String? getUserId() => _box.read<String>(_keyUserId);
  static Future<void> setUserId(String id) => _box.write(_keyUserId, id);

  static bool hasToken() {
    final token = getUserToken();
    return token != null && token.isNotEmpty;
  }

  // Theme Settings
  static bool? getDarkMode() => _box.read<bool>(_keyDarkMode);
  static Future<void> setDarkMode(bool isDark) =>
      _box.write(_keyDarkMode, isDark);

  // Layout Preferences
  static bool getSidebarCollapsed() =>
      _box.read<bool>(_keySidebarCollapsed) ?? false;
  static Future<void> setSidebarCollapsed(bool collapsed) =>
      _box.write(_keySidebarCollapsed, collapsed);

  // User Role (Prototype & RBAC)
  static String getUserRole() => _box.read<String>(_keyUserRole) ?? 'Admin';
  static Future<void> setUserRole(String role) =>
      _box.write(_keyUserRole, role);

  // Session Cleanup
  static Future<void> clearSession() async {
    await _box.remove(_keyToken);
    await _box.remove(_keyRefreshToken);
    await _box.remove(_keyUserId);
  }
}
