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
  static const String dashboard = '/dashboard';
  static const String login = '/login';
  static const String projects = '/projects';
  static const String timeLog = '/time-log';
  static const String resources = '/resources';
  static const String users = '/users';
  static const String templates = '/templates';
  static const String settings = '/settings';

  // Uppercase aliases for pattern compatibility
  // ignore: constant_identifier_names
  static const String SPLASH = splash;
  // ignore: constant_identifier_names
  static const String DASHBOARD = dashboard;
  // ignore: constant_identifier_names
  static const String LOGIN = login;
}
