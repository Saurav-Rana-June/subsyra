import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/methods/app_method.dart';

/// Global controller managing app-wide states such as theme mode,
/// responsive sidebar collapse state, and user session.
class GlobalController extends GetxController {
  // Theme state
  final RxBool isDarkMode = false.obs;

  // Sidebar collapse toggle state (for desktop web portal)
  final RxBool isSidebarCollapsed = false.obs;

  // User auth state
  final RxBool isAuthenticated = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadPersistedSettings();
  }

  void _loadPersistedSettings() {
    final savedDark = AppMethod.getDarkMode();
    if (savedDark != null) {
      isDarkMode.value = savedDark;
    }

    isSidebarCollapsed.value = AppMethod.getSidebarCollapsed();
    isAuthenticated.value = AppMethod.hasToken();
  }

  /// Toggle dark mode and persist preference
  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    AppMethod.setDarkMode(isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  /// Toggle sidebar expansion on desktop web
  void toggleSidebar() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
    AppMethod.setSidebarCollapsed(isSidebarCollapsed.value);
  }
}
