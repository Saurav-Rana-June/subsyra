import 'package:subsyra/infrastructure/environment/environment.dart';

/// Global application configuration and metadata.
abstract final class AppConfig {
  static const String appName = 'Subsyra';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Subscription & Billing Management';

  /// Scenario Kit developer overlay and in-app functional test UI.
  static const bool scenarioKitEnabled = false;

  static String get apiBaseUrl => Environment.baseUrl;
}
