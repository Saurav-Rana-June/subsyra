import 'package:subsyra/infrastructure/environment/environment.dart';

/// Global application configuration and metadata.
abstract final class AppConfig {
  static const String appName = 'Subsyra';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Subscription & Billing Management';

  static String get apiBaseUrl => Environment.baseUrl;
}
