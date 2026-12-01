import 'package:subsyra/config.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/models/auth/login_response_model.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Marker error used by [ApiClient] when blocking outbound HTTP in prototype mode.
class PrototypeModeNetworkBlocked {
  const PrototypeModeNetworkBlocked();
}

/// Prototype/demo helpers: session fixtures and UI-layer guards (no network).
abstract final class PrototypeMode {
  static bool get enabled => AppConfig.prototypeMode;

  static const String skipMessage = '__prototype_skip__';

  static const String sessionToken = 'prototype-mode-session-token';

  /// Returns `true` when a data fetch should be skipped (mock UI only).
  static bool guardFetch({bool silent = false, void Function(bool loading)? setLoading}) {
    if (!enabled) return false;
    if (!silent) {
      setLoading?.call(false);
    }
    return true;
  }

  /// Shows a success snackbar and returns `true` when a mutation should not call the API.
  static bool guardMutation(
    BaseService service, {
    String title = 'Prototype',
    String message = 'Action completed (prototype — no API call).',
  }) {
    if (!enabled) return false;
    service.showSuccess(message, title: title);
    return true;
  }

  static UserRole roleForEmail(String email) {
    final normalized = email.trim().toLowerCase();
    if (normalized.contains('customer')) {
      return UserRole.customer;
    }
    return UserRole.admin;
  }

  static UserModel userForLogin(String email) {
    final resolvedEmail =
        email.trim().isEmpty ? 'admin@subsyra.demo' : email.trim();
    final role = roleForEmail(resolvedEmail);
    if (role == UserRole.customer) {
      return UserModel(
        id: 42,
        fullName: 'Priya Sharma',
        firstName: 'Priya',
        lastName: 'Sharma',
        displayName: 'Priya S.',
        jobTitle: 'Product Lead',
        emailAddress: resolvedEmail,
        mobileNumber: '90000 00042',
        role: UserRole.customer,
        isEmailVerified: true,
      );
    }
    return UserModel(
      id: 1,
      fullName: 'Saurav Kumar',
      firstName: 'Saurav',
      lastName: 'Kumar',
      displayName: 'Saurav K.',
      jobTitle: 'Platform Admin',
      emailAddress: resolvedEmail,
      mobileNumber: '90000 00001',
      role: UserRole.admin,
      isEmailVerified: true,
    );
  }

  static LoginResponseModel loginResponseFor(String email) {
    final user = userForLogin(email);
    return LoginResponseModel(
      token: sessionToken,
      sessionId: 1,
      user: user,
    );
  }
}