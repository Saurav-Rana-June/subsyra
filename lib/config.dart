import 'package:subsyra/infrastructure/environment/environment.dart';

/// Global application configuration and metadata.
abstract final class AppConfig {
  static const String appName = 'Subsyra';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Subscription & Billing Management';

  /// Scenario Kit developer overlay and in-app functional test UI.
  static const bool scenarioKitEnabled = false;

  /// When `true`, the app uses built-in mock datasets only and never calls the backend.
  static const bool prototypeMode = false;

  /// When `true`, the app always uses light theme (no dark or system appearance).
  static const bool lightModeOnly = true;

  static String get apiBaseUrl => Environment.baseUrl;
}
