import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/config.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/services/auth_service.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

// =============================================================================
// PROTOTYPE ROLE CONFIGURATION
// =============================================================================
/// Manually set or dynamically track active user role using the [UserRole] enum:
///
/// - UserRole.admin    : Full platform administration, plan management, customer
///                       directory, invoices ledger, payments/refunds, and analytics.
/// - UserRole.customer : Subscriber portal, browse plans, manage personal subscriptions,
///                       billing & receipts, and profile.
UserRole currentRole =
    AppConfig.prototypeMode ? UserRole.admin : UserRole.customer;
// =============================================================================

/// Global controller managing app-wide states such as theme mode,
/// responsive sidebar collapse state, user session, and active prototype user role.
class GlobalController extends GetxController {
  GlobalController({AuthService? authService})
      : _authService = authService ?? AuthService();

  static GlobalController get to => Get.find<GlobalController>();

  /// Mirrors [AppConfig.prototypeMode] for mock-only UI with no backend calls.
  static bool get prototypeMode => AppConfig.prototypeMode;

  final AuthService _authService;
  bool _isHandlingSessionExpired = false;

  // Theme state
  final RxBool isDarkMode = false.obs;

  // Sidebar collapse toggle state (for desktop web portal)
  final RxBool isSidebarCollapsed = false.obs;

  // User auth state
  final RxBool isAuthenticated = false.obs;

  // Authenticated user profile state
  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final Rxn<Uint8List> localAvatarBytes = Rxn<Uint8List>(null);
  final RxBool isLoadingProfile = false.obs;
  final RxnString profileError = RxnString(null);

  /// Resolved avatar image URL of current user, if uploaded.
  String? get userProfilePictureUrl =>
      currentUser.value?.resolvedProfilePictureUrl;

  // Logout state
  final RxBool isLoggingOut = false.obs;

  /// Typed [UserRole] representation
  UserRole get role => currentUser.value?.role ?? currentRole;

  /// Whether current active role is Admin
  bool get isAdmin => role == UserRole.admin;

  /// Whether current active role is Customer
  bool get isCustomer => role == UserRole.customer;

  /// Feature gate backed by [AppPermissions] for the signed-in role.
  bool can(String feature) {
    ensureAppPermissionsSeeded();
    return AppPermissions.allows(role, feature);
  }

  /// String value of active role ('Admin' or 'Customer')
  String get roleValue => role.value;

  /// Display name of current user
  String get displayName =>
      currentUser.value?.fullName.trim().isNotEmpty == true
      ? currentUser.value!.fullName
      : (AppMethod.getUserName() ?? 'User');

  /// Email of current user
  String get userEmail =>
      currentUser.value?.emailAddress.trim().isNotEmpty == true
      ? currentUser.value!.emailAddress
      : (AppMethod.getUserEmail() ?? '');

  /// Initials generated from display name (e.g. 'SR')
  String get userInitials {
    final name = displayName.trim();
    if (name.isEmpty) return 'U';
    final parts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  void onInit() {
    super.onInit();
    _loadPersistedSettings();
  }

  void _loadPersistedSettings() {
    _applyLightOnlyTheme();

    isSidebarCollapsed.value = AppMethod.getSidebarCollapsed();
    isAuthenticated.value = AppMethod.hasToken();

    // Restore cached user profile if available
    final cachedData = AppMethod.getUserData();
    if (cachedData != null) {
      try {
        final cachedUser = UserModel.fromJson(cachedData);
        currentUser.value = cachedUser;
        currentRole = cachedUser.role;
      } catch (_) {}
    }

    if (prototypeMode) {
      currentRole = UserRole.admin;
      if (isAuthenticated.value) {
        final email = AppMethod.getUserEmail() ?? 'admin@subsyra.demo';
        final prototypeUser = PrototypeMode.userForLogin(email);
        currentUser.value = prototypeUser;
        currentRole = prototypeUser.role;
        unawaited(syncCurrentUser(prototypeUser));
      }
    } else if (isAuthenticated.value) {
      fetchProfileDetails(silent: true);
    }
  }

  /// Fetches the authenticated user profile from GET /api/users/me
  Future<UserModel?> fetchProfileDetails({bool silent = false}) async {
    if (prototypeMode) {
      if (!silent) isLoadingProfile.value = false;
      return currentUser.value;
    }
    if (!AppMethod.hasToken()) {
      isAuthenticated.value = false;
      currentUser.value = null;
      return null;
    }

    try {
      if (!silent) isLoadingProfile.value = true;
      profileError.value = null;

      final response = await _authService.getCurrentUser();
      if (response?.statusCode == 401) {
        await handleSessionExpired(message: response?.message);
        return null;
      }

      if (response != null && response.data != null) {
        final user = response.data!;
        currentUser.value = user;
        currentRole = user.role;
        isAuthenticated.value = true;

        // Persist session user metadata
        await syncCurrentUser(user);

        return user;
      } else {
        profileError.value =
            response?.message ?? 'Failed to load profile details.';
      }
    } catch (e) {
      profileError.value = e.toString();
    } finally {
      if (!silent) isLoadingProfile.value = false;
    }
    return null;
  }

  Future<void> _clearSessionState({required bool navigateToLogin}) async {
    isAuthenticated.value = false;
    currentUser.value = null;
    localAvatarBytes.value = null;
    currentRole = prototypeMode ? UserRole.admin : UserRole.customer;
    isLoadingProfile.value = false;
    await AppMethod.clearSession();

    if (navigateToLogin) {
      if (Get.key.currentState != null && Get.currentRoute != Routes.login) {
        Get.offAllNamed(Routes.login);
      } else if (Get.key.currentState == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!isAuthenticated.value &&
              Get.key.currentState != null &&
              Get.currentRoute != Routes.login) {
            Get.offAllNamed(Routes.login);
          }
        });
      }
    }

    if (Get.isRegistered<ProfileController>()) {
      Get.delete<ProfileController>(force: true);
    }
  }

  /// Terminates the active session cleanly when any API returns 401
  /// (expired, revoked, or invalid token) and redirects the app to login.
  Future<void> handleSessionExpired({String? message}) async {
    if (_isHandlingSessionExpired) return;
    _isHandlingSessionExpired = true;
    try {
      final notice = (message != null && message.trim().isNotEmpty)
          ? message.trim()
          : 'Your token is expired or invalid! Please login again.';
      profileError.value = notice;

      final wasOutsideLogin = Get.currentRoute != Routes.login;
      await _clearSessionState(navigateToLogin: true);

      if (wasOutsideLogin) {
        CustomSnackbar.showWarning(
          title: 'Session Expired',
          message: notice,
        );
      }
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        _isHandlingSessionExpired = false;
      });
    }
  }

  /// Invalidates active token with DELETE /api/users/logout, purges local session, and navigates to login
  Future<void> logout() async {
    try {
      isLoggingOut.value = true;
      await _authService.logout();
    } catch (_) {
      // Local session is always cleared regardless of network error
    } finally {
      isLoggingOut.value = false;
      await _clearSessionState(navigateToLogin: true);
    }
  }

  /// Updates the active user snapshot in memory and persistent storage.
  Future<void> syncCurrentUser(UserModel user) async {
    currentUser.value = user;
    if (user.profilePicture != null && user.profilePicture!.isNotEmpty) {
      localAvatarBytes.value = null;
    }
    currentRole = user.role;
    isAuthenticated.value = true;
    await AppMethod.setUserId(user.id.toString());
    await AppMethod.setUserEmail(user.emailAddress);
    await AppMethod.setUserName(user.fullName);
    await AppMethod.setUserData(user.toJson());
    await AppMethod.setUserRole(user.role.value);
    applyThemePreference(user.preferences.theme);
  }

  /// Appearance is fixed to light mode when [AppConfig.lightModeOnly] is enabled.
  void applyThemePreference(String themeKey) {
    if (AppConfig.lightModeOnly) {
      _applyLightOnlyTheme();
      return;
    }
    switch (themeKey) {
      case 'dark':
        isDarkMode.value = true;
        AppMethod.setDarkMode(true);
        Get.changeThemeMode(ThemeMode.dark);
        break;
      case 'light':
        isDarkMode.value = false;
        AppMethod.setDarkMode(false);
        Get.changeThemeMode(ThemeMode.light);
        break;
      case 'system':
      default:
        Get.changeThemeMode(ThemeMode.system);
        break;
    }
  }

  void _applyLightOnlyTheme() {
    isDarkMode.value = false;
    AppMethod.setDarkMode(false);
    Get.changeThemeMode(ThemeMode.light);
  }

  /// No-op while [AppConfig.lightModeOnly] is enabled.
  void toggleTheme() {
    if (AppConfig.lightModeOnly) {
      _applyLightOnlyTheme();
      return;
    }
    isDarkMode.value = !isDarkMode.value;
    AppMethod.setDarkMode(isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  /// Toggle sidebar expansion on desktop web
  void toggleSidebar() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
    AppMethod.setSidebarCollapsed(isSidebarCollapsed.value);
  }
}
