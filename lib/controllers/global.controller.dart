import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/methods/app_method.dart';

// =============================================================================
// PROTOTYPE ROLE CONFIGURATION
// =============================================================================
/// Manually set the active prototype role here using the [UserRole] enum:
///
/// - UserRole.admin    : Full platform administration, plan management, customer
///                       directory, invoices ledger, payments/refunds, and analytics.
/// - UserRole.customer : Subscriber portal, browse plans, manage personal subscriptions,
///                       billing & receipts, and profile.
UserRole currentRole = UserRole.admin;
// =============================================================================

/// Global controller managing app-wide states such as theme mode,
/// responsive sidebar collapse state, user session, and active prototype user role.
class GlobalController extends GetxController {
  static GlobalController get to => Get.find<GlobalController>();

  // Theme state
  final RxBool isDarkMode = false.obs;

  // Sidebar collapse toggle state (for desktop web portal)
  final RxBool isSidebarCollapsed = false.obs;

  // User auth state
  final RxBool isAuthenticated = false.obs;

  /// Whether current active role is Admin
  bool get isAdmin => currentRole == UserRole.admin;

  /// Whether current active role is Customer
  bool get isCustomer => currentRole == UserRole.customer;

  /// Typed [UserRole] representation of [currentRole]
  UserRole get role => currentRole;

  /// String value of active role ('Admin' or 'Customer')
  String get roleValue => currentRole.value;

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
