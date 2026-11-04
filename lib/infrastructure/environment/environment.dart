/// Supported runtime environments for the Subsyra portal.
enum EnvironmentType { dev, staging, prod }

/// Active environment configuration and API URLs.
abstract final class Environment {
  /// Base host provided for Subsyra backend services
  static const String railwayBaseUrl =
      'https://subsyrabackend-production.up.railway.app/api';

  static const EnvironmentType activeEnv = EnvironmentType.prod;

  static String get baseUrl {
    switch (activeEnv) {
      case EnvironmentType.dev:
      case EnvironmentType.staging:
      case EnvironmentType.prod:
        return railwayBaseUrl;
    }
  }

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
