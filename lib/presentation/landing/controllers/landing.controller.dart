import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Controller managing shell layout state, sidebar collapse state,
/// and route switching for [LandingScreen].
class LandingController extends GetxController {
  final Logger logger = Logger();

  final RxBool isSidebarCollapsed = false.obs;
  final RxString currentRoute = Routes.dashboard.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    logger.i('LandingController initialized');
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Toggles sidebar between expanded and compact modes
  void toggleSidebar() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
  }

  /// Switches active screen destination in the changeable content area
  void onNavigate(String route) {
    currentRoute.value = route;
    logger.i('Landing navigation switched to: $route');
  }

  /// Resolves the human-readable page title for the topbar
  String getPageTitle(String route) {
    switch (route) {
      case Routes.subscriptions:
        return 'Subscriptions';
      case Routes.plans:
        return 'Plans & Pricing';
      case Routes.customers:
        return 'Customers';
      case Routes.invoices:
        return 'Invoices';
      case Routes.payments:
        return 'Payments';
      case Routes.analytics:
        return 'Analytics';
      case Routes.settings:
        return 'Settings';
      case Routes.profile:
        return 'Profile';
      case Routes.dashboard:
      default:
        return 'Dashboard';
    }
  }

  /// Current title based on active route
  String get currentTitle => getPageTitle(currentRoute.value);

  /// Resolves the optional subtitle description for the topbar
  String? getPageSubtitle(String route) {
    switch (route) {
      case Routes.subscriptions:
        return 'Manage your recurring plans, billing cycles, and payment methods.';
      case Routes.customers:
        return 'Subscriber profiles, payment methods & history';
      case Routes.invoices:
        return 'Issued invoices, tax receipts & overdue items';
      case Routes.analytics:
        return 'Financial & SaaS intelligence overview';
      case Routes.profile:
        return 'Your personal account, security & preferences';
      default:
        return null;
    }
  }

  /// Current subtitle based on active route
  String? get currentSubtitle => getPageSubtitle(currentRoute.value);

  /// Callback for support action button
  void onSupportPressed() {
    logger.i('Support button clicked');
  }
}
