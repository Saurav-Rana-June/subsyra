// ignore_for_file: file_names
// Product permission catalog. The app loads the same library from
// lib/infrastructure/permissions/permissions.dart (Flutter only compiles lib/).
// Edit both copies together, or edit the lib file and copy it here.
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';

/// Stable feature ids. Add a new constant, then call [AppPermissions.grant].
abstract final class AppFeature {
  // Shell
  static const shellNotifications = 'shell.notifications';
  static const shellSupport = 'shell.support';
  static const shellGlobalSearch = 'shell.globalSearch';
  static const shellOpenProfile = 'shell.openProfile';

  // Dashboard
  static const dashboardView = 'dashboard.view';
  static const dashboardPersonalHero = 'dashboard.personalHero';
  static const dashboardPlatformOverview = 'dashboard.platformOverview';

  // Subscriptions
  static const subscriptionsView = 'subscriptions.view';
  static const subscriptionsListAllUsers = 'subscriptions.listAllUsers';
  static const subscriptionsCreate = 'subscriptions.create';
  static const subscriptionsManageOwn = 'subscriptions.manageOwn';
  static const subscriptionsPayNow = 'subscriptions.payNow';
  static const subscriptionsPauseResume = 'subscriptions.pauseResume';
  static const subscriptionsCancel = 'subscriptions.cancel';
  static const subscriptionsReactivate = 'subscriptions.reactivate';
  static const subscriptionsChangePlan = 'subscriptions.changePlan';
  static const subscriptionsViewInvoices = 'subscriptions.viewInvoices';
  static const subscriptionsUpdatePaymentMethod =
      'subscriptions.updatePaymentMethod';
  static const subscriptionsIssueRefund = 'subscriptions.issueRefund';
  static const subscriptionsViewDetails = 'subscriptions.viewDetails';

  // Plans
  static const plansView = 'plans.view';
  static const plansSubscribe = 'plans.subscribe';
  static const plansChangePlan = 'plans.changePlan';
  static const plansContactSales = 'plans.contactSales';
  static const plansManageCatalog = 'plans.manageCatalog';

  // Customers
  static const customersView = 'customers.view';
  static const customersCreate = 'customers.create';
  static const customersEdit = 'customers.edit';
  static const customersViewDetails = 'customers.viewDetails';

  // Invoices
  static const invoicesView = 'invoices.view';
  static const invoicesExport = 'invoices.export';
  static const invoicesDownload = 'invoices.download';
  static const invoicesPrint = 'invoices.print';
  static const invoicesResend = 'invoices.resend';
  static const invoicesCreateManual = 'invoices.createManual';
  static const invoicesMarkPaid = 'invoices.markPaid';
  static const invoicesVoid = 'invoices.void';

  // Payments
  static const paymentsView = 'payments.view';
  static const paymentsExport = 'payments.export';
  static const paymentsIssueRefund = 'payments.issueRefund';
  static const paymentsDownloadReceipt = 'payments.downloadReceipt';
  static const paymentsRetry = 'payments.retry';

  // Analytics
  static const analyticsView = 'analytics.view';
  static const analyticsExport = 'analytics.export';
  static const analyticsChangeRange = 'analytics.changeRange';

  // Settings
  static const settingsView = 'settings.view';
  static const settingsSave = 'settings.save';

  // Profile (self)
  static const profileView = 'profile.view';
  static const profileEdit = 'profile.edit';
  static const profileAvatar = 'profile.avatar';
  static const profileSecurity = 'profile.security';
  static const profileSessions = 'profile.sessions';
  static const profileNotifications = 'profile.notifications';
  static const profileExportData = 'profile.exportData';
  static const profileDeleteAccount = 'profile.deleteAccount';

  /// Module entry used by the shell route guard.
  static const Map<String, String> routeFeature = {
    Routes.dashboard: dashboardView,
    Routes.subscriptions: subscriptionsView,
    Routes.plans: plansView,
    Routes.customers: customersView,
    Routes.invoices: invoicesView,
    Routes.payments: paymentsView,
    Routes.analytics: analyticsView,
    Routes.settings: settingsView,
    Routes.profile: profileView,
  };
}

/// One sidebar destination. Icons stay in the sidebar widget; titles live here
/// so a new role can ship its own nav without editing every screen.
class PermissionNavItem {
  const PermissionNavItem({
    required this.route,
    required this.title,
    required this.tooltip,
  });

  final String route;
  final String title;
  final String tooltip;
}

/// Dynamic role → feature allow-list for Subsyra.
///
/// Unknown roles and unknown features are denied. Register a role with
/// [registerRole], then [grant] / [revoke] individual features. Navigation for
/// that role is set with [setNavigation].
class AppPermissions {
  AppPermissions._();

  static final Map<String, Map<String, bool>> _matrix = {};
  static final Map<String, List<PermissionNavItem>> _navigation = {};

  static String roleKeyOf(UserRole role) => role.value.toLowerCase();

  static void registerRole(String roleKey) {
    final key = roleKey.trim().toLowerCase();
    _matrix.putIfAbsent(key, () => <String, bool>{});
    _navigation.putIfAbsent(key, () => <PermissionNavItem>[]);
  }

  static void grant(String roleKey, String feature, {bool allowed = true}) {
    final key = roleKey.trim().toLowerCase();
    registerRole(key);
    _matrix[key]![feature] = allowed;
  }

  static void revoke(String roleKey, String feature) =>
      grant(roleKey, feature, allowed: false);

  static void setNavigation(String roleKey, List<PermissionNavItem> items) {
    final key = roleKey.trim().toLowerCase();
    registerRole(key);
    _navigation[key] = List<PermissionNavItem>.from(items);
  }

  static bool allows(UserRole role, String feature) =>
      allowsKey(roleKeyOf(role), feature);

  static bool allowsKey(String roleKey, String feature) {
    ensureAppPermissionsSeeded();
    final key = roleKey.trim().toLowerCase();
    return _matrix[key]?[feature] ?? false;
  }

  static bool allowsRoute(UserRole role, String route) {
    final feature = AppFeature.routeFeature[route];
    if (feature == null) return false;
    return allows(role, feature);
  }

  static List<PermissionNavItem> navigationFor(UserRole role) {
    ensureAppPermissionsSeeded();
    final items = _navigation[roleKeyOf(role)];
    if (items == null || items.isEmpty) {
      return List<PermissionNavItem>.from(_navigation['admin'] ?? const []);
    }
    return List<PermissionNavItem>.from(items);
  }

  /// First allowed shell route for a role (post-login / landing default).
  static String homeRouteFor(UserRole role) {
    ensureAppPermissionsSeeded();
    if (allows(role, AppFeature.dashboardView)) {
      return Routes.dashboard;
    }
    final nav = navigationFor(role);
    if (nav.isNotEmpty) {
      return nav.first.route;
    }
    return Routes.subscriptions;
  }

  static void _seed() {
    if (_matrix.isNotEmpty) return;

    const admin = 'admin';
    const customer = 'customer';

    void both(String feature, bool adminAllowed, bool customerAllowed) {
      grant(admin, feature, allowed: adminAllowed);
      grant(customer, feature, allowed: customerAllowed);
    }

    both(AppFeature.shellNotifications, true, true);
    both(AppFeature.shellSupport, true, true);
    both(AppFeature.shellGlobalSearch, true, true);
    both(AppFeature.shellOpenProfile, true, true);

    // Dashboard is admin-only; customers land on My Subscriptions.
    both(AppFeature.dashboardView, true, false);
    both(AppFeature.dashboardPersonalHero, false, false);
    both(AppFeature.dashboardPlatformOverview, true, false);

    both(AppFeature.subscriptionsView, true, true);
    both(AppFeature.subscriptionsListAllUsers, true, false);
    both(AppFeature.subscriptionsCreate, true, false);
    both(AppFeature.subscriptionsManageOwn, false, true);
    both(AppFeature.subscriptionsPayNow, true, true);
    both(AppFeature.subscriptionsPauseResume, true, true);
    both(AppFeature.subscriptionsCancel, true, true);
    both(AppFeature.subscriptionsReactivate, true, true);
    both(AppFeature.subscriptionsChangePlan, true, true);
    both(AppFeature.subscriptionsViewInvoices, true, true);
    both(AppFeature.subscriptionsUpdatePaymentMethod, true, true);
    both(AppFeature.subscriptionsIssueRefund, true, false);
    both(AppFeature.subscriptionsViewDetails, true, true);

    both(AppFeature.plansView, true, true);
    both(AppFeature.plansSubscribe, false, true);
    both(AppFeature.plansChangePlan, false, true);
    both(AppFeature.plansContactSales, true, true);
    both(AppFeature.plansManageCatalog, true, false);

    both(AppFeature.customersView, true, false);
    both(AppFeature.customersCreate, true, false);
    both(AppFeature.customersEdit, true, false);
    both(AppFeature.customersViewDetails, true, false);

    both(AppFeature.invoicesView, true, true);
    both(AppFeature.invoicesExport, true, true);
    both(AppFeature.invoicesDownload, true, true);
    both(AppFeature.invoicesPrint, true, true);
    both(AppFeature.invoicesResend, true, true);
    both(AppFeature.invoicesCreateManual, true, false);
    both(AppFeature.invoicesMarkPaid, true, false);
    both(AppFeature.invoicesVoid, true, false);

    both(AppFeature.paymentsView, true, false);
    both(AppFeature.paymentsExport, true, false);
    both(AppFeature.paymentsIssueRefund, true, false);
    both(AppFeature.paymentsDownloadReceipt, true, false);
    both(AppFeature.paymentsRetry, true, false);

    both(AppFeature.analyticsView, true, false);
    both(AppFeature.analyticsExport, true, false);
    both(AppFeature.analyticsChangeRange, true, false);

    both(AppFeature.settingsView, true, false);
    both(AppFeature.settingsSave, true, false);

    both(AppFeature.profileView, true, true);
    both(AppFeature.profileEdit, true, true);
    both(AppFeature.profileAvatar, true, true);
    both(AppFeature.profileSecurity, true, true);
    both(AppFeature.profileSessions, true, true);
    both(AppFeature.profileNotifications, true, true);
    both(AppFeature.profileExportData, true, true);
    both(AppFeature.profileDeleteAccount, true, true);

    setNavigation(admin, const [
      PermissionNavItem(
        route: Routes.dashboard,
        title: 'Dashboard',
        tooltip: 'Performance overview, KPI metrics & charts',
      ),
      PermissionNavItem(
        route: Routes.subscriptions,
        title: 'Subscriptions',
        tooltip: 'Active, renewing, paused & cancelled subscriptions',
      ),
      PermissionNavItem(
        route: Routes.plans,
        title: 'Plans',
        tooltip: 'Plan tiers, pricing models & feature entitlements',
      ),
      PermissionNavItem(
        route: Routes.customers,
        title: 'Customers',
        tooltip: 'Subscriber profiles, payment methods & history',
      ),
      PermissionNavItem(
        route: Routes.invoices,
        title: 'Invoices',
        tooltip: 'Issued invoices, tax receipts & overdue items',
      ),
      PermissionNavItem(
        route: Routes.payments,
        title: 'Payments',
        tooltip: 'Gateway transactions, settlements & refunds',
      ),
      PermissionNavItem(
        route: Routes.analytics,
        title: 'Analytics',
        tooltip: 'MRR / ARR tracking, churn rates & forecasts',
      ),
      PermissionNavItem(
        route: Routes.settings,
        title: 'Settings',
        tooltip: 'Billing configurations, tax rules & team access',
      ),
    ]);

    setNavigation(customer, const [
      PermissionNavItem(
        route: Routes.subscriptions,
        title: 'My Subscriptions',
        tooltip: 'Manage your active plan, upgrade or cancel',
      ),
      PermissionNavItem(
        route: Routes.plans,
        title: 'Plans',
        tooltip: 'Browse available pricing plans & upgrades',
      ),
      PermissionNavItem(
        route: Routes.invoices,
        title: 'Invoices',
        tooltip: 'Personal billing history, receipts & invoices',
      ),
      PermissionNavItem(
        route: Routes.profile,
        title: 'Profile',
        tooltip: 'Your account details, security & credentials',
      ),
    ]);
  }
}

/// Ensures the default Admin and Customer matrix exists before first read.
void ensureAppPermissionsSeeded() => AppPermissions._seed();
