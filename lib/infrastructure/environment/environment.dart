/// Supported runtime environments for the Subsyra portal.
enum EnvironmentType { dev, staging, prod }

/// Active environment configuration and API URLs.
abstract final class Environment {
  static const EnvironmentType activeEnv = EnvironmentType.dev;

  static String get baseUrl {
    switch (activeEnv) {
      case EnvironmentType.dev:
        return 'http://127.0.0.1:8000/api/v1';
      case EnvironmentType.staging:
        return 'https://staging-api.subsyra.com/api/v1';
      case EnvironmentType.prod:
        return 'https://api.subsyra.com/api/v1';
    }
  }

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
