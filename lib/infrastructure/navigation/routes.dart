import 'package:subsyra/data/methods/app_method.dart';

/// Centralized route paths for Subsyra Web Portal.
abstract final class Routes {
  static Future<String> get initialRoute async {
    // Determine initial route based on session token
    if (AppMethod.hasToken()) {
      return dashboard;
    }
    return dashboard; // Default to dashboard for development/portal preview
  }

  // Canonical paths
  static const String splash = '/splash';
  static const String landing = '/landing';
  static const String dashboard = '/dashboard';
  static const String login = '/login';
  static const String subscriptions = '/subscriptions';
  static const String plans = '/plans';
  static const String customers = '/customers';
  static const String invoices = '/invoices';
  static const String payments = '/payments';
  static const String analytics = '/analytics';
  static const String settings = '/settings';

  // Uppercase aliases for pattern compatibility
  // ignore: constant_identifier_names
  static const String SPLASH = splash;
  // ignore: constant_identifier_names
  static const String LANDING = landing;
  // ignore: constant_identifier_names
  static const String DASHBOARD = dashboard;
  // ignore: constant_identifier_names
  static const String LOGIN = login;
  // ignore: constant_identifier_names
  static const String SUBSCRIPTIONS = subscriptions;
  // ignore: constant_identifier_names
  static const String PLANS = plans;
  // ignore: constant_identifier_names
  static const String CUSTOMERS = customers;
  // ignore: constant_identifier_names
  static const String INVOICES = invoices;
  // ignore: constant_identifier_names
  static const String PAYMENTS = payments;
  // ignore: constant_identifier_names
  static const String ANALYTICS = analytics;
  // ignore: constant_identifier_names
  static const String SETTINGS = settings;
}
