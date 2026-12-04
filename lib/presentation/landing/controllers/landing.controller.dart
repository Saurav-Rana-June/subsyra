import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';

/// Controller managing shell layout state, sidebar collapse state,
/// and route switching for [LandingScreen].
class LandingController extends GetxController {
  final Logger logger = Logger();

  final RxBool isSidebarCollapsed = false.obs;
  final RxString currentRoute = Routes.subscriptions.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
    _syncInitialRoute();
    logger.i('LandingController initialized');
  }

  void _syncInitialRoute() {
    final role = Get.isRegistered<GlobalController>()
        ? GlobalController.to.role
        : UserRole.admin;
    ensureAppPermissionsSeeded();
    final deepLink = Get.currentRoute;
    final feature = AppFeature.routeFeature[deepLink];
    if (feature != null &&
        Get.isRegistered<GlobalController>() &&
        GlobalController.to.can(feature)) {
      currentRoute.value = deepLink;
      return;
    }
    currentRoute.value = AppPermissions.homeRouteFor(role);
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
    if (route == Routes.invoices &&
        Get.isRegistered<InvoicesController>()) {
      Get.find<InvoicesController>().clearSubscriptionFilter(refresh: false);
    }
    currentRoute.value = route;
    logger.i('Landing navigation switched to: $route');
  }

  /// Opens Invoices, optionally filtered to one subscription.
  void navigateToInvoices({int? subscriptionId}) {
    if (Get.isRegistered<InvoicesController>()) {
      Get.find<InvoicesController>().applySubscriptionFilter(subscriptionId);
    }
    currentRoute.value = Routes.invoices;
    logger.i(
      'Landing navigation switched to invoices'
      '${subscriptionId != null ? ' (subscription $subscriptionId)' : ''}',
    );
  }

  /// Resolves the human-readable page title for the topbar
  String getPageTitle(String route) {
    final isCustomer = Get.isRegistered<GlobalController>() &&
        GlobalController.to.isCustomer;

    switch (route) {
      case Routes.subscriptions:
        return isCustomer ? 'My Subscriptions' : 'Subscriptions';
      case Routes.plans:
        return isCustomer ? 'Plans & Pricing' : 'Plans Management';
      case Routes.customers:
        return 'Customers';
      case Routes.invoices:
        return isCustomer ? 'Billing & Invoices' : 'Invoices';
      case Routes.payments:
        return isCustomer ? 'Payment History' : 'Payments';
      case Routes.analytics:
        return 'Analytics';
      case Routes.settings:
        return 'Settings';
      case Routes.profile:
        return isCustomer ? 'My Profile' : 'Admin Profile';
      case Routes.dashboard:
      default:
        return 'Dashboard';
    }
  }

  /// Current title based on active route
  String get currentTitle => getPageTitle(currentRoute.value);

  /// Resolves the optional subtitle description for the topbar
  String? getPageSubtitle(String route) {
    final isCustomer = Get.isRegistered<GlobalController>() &&
        GlobalController.to.isCustomer;

    switch (route) {
      case Routes.subscriptions:
        return isCustomer
            ? 'Manage your active subscription, billing cycle, and plan changes.'
            : 'Manage recurring plans, billing cycles, and platform subscriptions.';
      case Routes.plans:
        return isCustomer
            ? 'Choose the right tier for your team with flexible billing intervals.'
            : 'Create, configure, and archive subscription catalog plans.';
      case Routes.customers:
        return 'Subscriber profiles, payment methods & history';
      case Routes.invoices:
        return isCustomer
            ? 'View and download your past billing receipts and tax invoices.'
            : 'Issued invoices, tax receipts & overdue items';
      case Routes.payments:
        return isCustomer
            ? 'Inspect your payment transactions and settlement receipts.'
            : 'Gateway transactions, settlements & refunds';
      case Routes.analytics:
        return 'Financial & SaaS intelligence overview';
      case Routes.profile:
        return isCustomer
            ? 'Your personal account details, credentials & security.'
            : 'Platform administrator credentials and operational preferences.';
      case Routes.dashboard:
        return isCustomer
            ? 'Overview of your active subscription and upcoming renewal.'
            : null;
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
