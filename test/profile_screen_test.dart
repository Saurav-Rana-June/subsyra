import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/services/auth_service.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/profile/profile.screen.dart';

class _FakeProfileAuthService extends AuthService {
  UserModel mockUser = UserModel(
    id: 7,
    fullName: 'Aarav Mehta',
    firstName: 'Aarav',
    lastName: 'Mehta',
    displayName: 'Aarav M.',
    jobTitle: 'VP Engineering',
    emailAddress: 'aarav@subsyra.example',
    countryCode: '+91',
    mobileNumber: '9876543210',
    role: UserRole.admin,
    isEmailVerified: true,
    twoFactorEnabled: false,
    preferences: const UserPreferencesModel(
      language: 'en-US',
      timezone: 'IST',
      dateFormat: 'DD.MM.YYYY',
      theme: 'system',
    ),
    notifications: const UserNotificationsModel(
      securityAlerts: true,
      billingSummaries: true,
      paymentFailures: true,
      productUpdates: false,
      billingFrequency: 'weekly',
    ),
  );

  List<UserSessionItemModel> mockSessions = [
    const UserSessionItemModel(
      id: 101,
      device: 'Chrome on Windows',
      location: '103.21.0.1 · Kolkata, IN',
      lastActive: 'Active now',
      isCurrent: true,
    ),
    const UserSessionItemModel(
      id: 102,
      device: 'Safari on macOS',
      location: '49.36.0.9 · Mumbai, IN',
      lastActive: '2 hours ago',
      isCurrent: false,
    ),
  ];

  Map<String, dynamic>? lastUpdatePayload;
  UserPreferencesModel? lastPreferences;
  UserNotificationsModel? lastNotifications;
  bool changePasswordCalled = false;
  bool exportCalled = false;
  bool deleteCalled = false;
  String? uploadedFilename;
  String? uploadedMimeType;
  int? uploadedByteLength;

  @override
  Future<ApiResponse<UserModel>> uploadProfilePicture({
    required List<int> bytes,
    required String filename,
    required String mimeType,
  }) async {
    uploadedFilename = filename;
    uploadedMimeType = mimeType;
    uploadedByteLength = bytes.length;
    return ApiResponse<UserModel>(
      success: true,
      statusCode: 200,
      message: 'Profile picture uploaded successfully.',
      data: mockUser,
    );
  }

  @override
  Future<ApiResponse<UserModel>?> getCurrentUser() async {
    return ApiResponse<UserModel>(
      success: true,
      statusCode: 200,
      message: 'Fetched',
      data: mockUser,
    );
  }

  @override
  Future<ApiResponse<UserModel>> updateProfile(
    Map<String, dynamic> payload,
  ) async {
    lastUpdatePayload = payload;
    final newEmail = payload['email_address'] as String? ?? mockUser.emailAddress;
    final emailChanged = newEmail != mockUser.emailAddress;
    mockUser = UserModel(
      id: mockUser.id,
      fullName:
          '${payload['first_name'] ?? mockUser.firstName} ${payload['last_name'] ?? mockUser.lastName}'
              .trim(),
      firstName: payload['first_name'] as String? ?? mockUser.firstName,
      lastName: payload['last_name'] as String? ?? mockUser.lastName,
      displayName: payload['display_name'] as String? ?? mockUser.displayName,
      jobTitle: payload['job_title'] as String? ?? mockUser.jobTitle,
      emailAddress: newEmail,
      countryCode: payload['country_code'] as String? ?? mockUser.countryCode,
      mobileNumber: payload['mobile_number'] as String? ?? mockUser.mobileNumber,
      avatarToneIndex:
          payload['avatar_tone_index'] as int? ?? mockUser.avatarToneIndex,
      role: mockUser.role,
      isEmailVerified: emailChanged ? false : mockUser.isEmailVerified,
      twoFactorEnabled: mockUser.twoFactorEnabled,
      preferences: payload['preferences'] is Map<String, dynamic>
          ? UserPreferencesModel.fromJson(
              payload['preferences'] as Map<String, dynamic>,
            )
          : mockUser.preferences,
      notifications: payload['notifications'] is Map<String, dynamic>
          ? UserNotificationsModel.fromJson(
              payload['notifications'] as Map<String, dynamic>,
            )
          : mockUser.notifications,
    );
    return ApiResponse<UserModel>(
      success: true,
      statusCode: 200,
      message: emailChanged
          ? 'Profile saved. Verification link sent to $newEmail.'
          : 'User profile details updated successfully',
      data: mockUser,
    );
  }

  @override
  Future<ApiResponse<UserPreferencesModel>> updatePreferences(
    UserPreferencesModel prefs,
  ) async {
    lastPreferences = prefs;
    mockUser = UserModel(
      id: mockUser.id,
      fullName: mockUser.fullName,
      firstName: mockUser.firstName,
      lastName: mockUser.lastName,
      displayName: mockUser.displayName,
      jobTitle: mockUser.jobTitle,
      emailAddress: mockUser.emailAddress,
      countryCode: mockUser.countryCode,
      mobileNumber: mockUser.mobileNumber,
      avatarToneIndex: mockUser.avatarToneIndex,
      role: mockUser.role,
      isEmailVerified: mockUser.isEmailVerified,
      twoFactorEnabled: mockUser.twoFactorEnabled,
      preferences: prefs,
      notifications: mockUser.notifications,
    );
    return ApiResponse<UserPreferencesModel>(
      success: true,
      statusCode: 200,
      message: 'Preferences saved.',
      data: prefs,
    );
  }

  @override
  Future<ApiResponse<UserNotificationsModel>> updateNotificationPreferences(
    UserNotificationsModel notifications,
  ) async {
    lastNotifications = notifications;
    mockUser = UserModel(
      id: mockUser.id,
      fullName: mockUser.fullName,
      firstName: mockUser.firstName,
      lastName: mockUser.lastName,
      displayName: mockUser.displayName,
      jobTitle: mockUser.jobTitle,
      emailAddress: mockUser.emailAddress,
      countryCode: mockUser.countryCode,
      mobileNumber: mockUser.mobileNumber,
      avatarToneIndex: mockUser.avatarToneIndex,
      role: mockUser.role,
      isEmailVerified: mockUser.isEmailVerified,
      twoFactorEnabled: mockUser.twoFactorEnabled,
      preferences: mockUser.preferences,
      notifications: notifications,
    );
    return ApiResponse<UserNotificationsModel>(
      success: true,
      statusCode: 200,
      message: 'Notification preferences saved.',
      data: notifications,
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> resendEmailVerification() async {
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Verification link sent.',
      data: {'verification_token': 'tok_verify_123'},
    );
  }

  @override
  Future<ApiResponse<UserModel>> confirmEmailVerification(String token) async {
    if (token != 'tok_verify_123') {
      return const ApiResponse<UserModel>(
        success: false,
        statusCode: 400,
        message: 'Invalid token',
      );
    }
    mockUser = UserModel(
      id: mockUser.id,
      fullName: mockUser.fullName,
      firstName: mockUser.firstName,
      lastName: mockUser.lastName,
      displayName: mockUser.displayName,
      jobTitle: mockUser.jobTitle,
      emailAddress: mockUser.emailAddress,
      countryCode: mockUser.countryCode,
      mobileNumber: mockUser.mobileNumber,
      role: mockUser.role,
      isEmailVerified: true,
      twoFactorEnabled: mockUser.twoFactorEnabled,
      preferences: mockUser.preferences,
      notifications: mockUser.notifications,
    );
    return ApiResponse<UserModel>(
      success: true,
      statusCode: 200,
      message: 'Email address verified successfully.',
      data: mockUser,
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> changePassword({
    required String currentPassword,
    required String newPassword,
    String? confirmPassword,
  }) async {
    changePasswordCalled = true;
    mockSessions.removeWhere((s) => !s.isCurrent);
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Password updated successfully. Other devices must sign in again.',
      data: {'revoked_sessions_count': 1},
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> setupTwoFactor() async {
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: '2FA setup initialized',
      data: {
        'secret': 'JBSWY3DPEHPK3PXP',
        'otpauth_url': 'otpauth://totp/Subsyra:aarav?secret=JBSWY3DPEHPK3PXP',
      },
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> enableTwoFactor({
    required String code,
    String? secret,
  }) async {
    if (code != '123456') {
      return const ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: 400,
        message: 'Invalid 6-digit code.',
      );
    }
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Two-factor authentication enabled.',
      data: {
        'two_factor_enabled': true,
        'recovery_codes': [
          'SUB-1111-2222',
          'SUB-3333-4444',
          'SUB-5555-6666',
        ],
      },
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> disableTwoFactor({
    String? password,
    String? code,
  }) async {
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Two-factor authentication disabled.',
      data: {'two_factor_enabled': false},
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> regenerateRecoveryCodes() async {
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'New recovery codes generated.',
      data: {
        'recovery_codes': ['SUB-9999-0001', 'SUB-9999-0002'],
      },
    );
  }

  @override
  Future<ApiResponse<List<UserSessionItemModel>>> getSessions() async {
    return ApiResponse<List<UserSessionItemModel>>(
      success: true,
      statusCode: 200,
      message: 'Fetched',
      data: List<UserSessionItemModel>.from(mockSessions),
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> revokeSession(int sessionId) async {
    mockSessions.removeWhere((s) => s.id == sessionId);
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Safari on macOS was logged out.',
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> revokeOtherSessions() async {
    mockSessions.removeWhere((s) => !s.isCurrent);
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Logged out of all other sessions.',
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> exportPersonalData() async {
    exportCalled = true;
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Ready',
      data: {
        'profile': {'id': 7, 'email': 'aarav@subsyra.example'},
      },
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> deleteAccount({
    required String password,
    String? reason,
  }) async {
    if (password != 'RightPassword') {
      return const ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: 400,
        message: 'Incorrect password. Account deletion aborted.',
      );
    }
    deleteCalled = true;
    return const ApiResponse<Map<String, dynamic>>(
      success: true,
      statusCode: 200,
      message: 'Account permanently deactivated.',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('ProfileController API Integration Tests', () {
    late _FakeProfileAuthService fakeAuth;
    late ProfileController controller;

    setUp(() {
      Get.reset();
      Get.testMode = true;
      Get.put<GlobalController>(GlobalController());
      fakeAuth = _FakeProfileAuthService();
      controller = Get.put<ProfileController>(
        ProfileController(authService: fakeAuth),
      );
    });

    tearDown(() {
      Get.reset();
    });

    test('Loads live profile + sessions, saves each section, and verifies changed email',
        () async {
      await Future<void>.delayed(Duration.zero);

      expect(controller.firstNameController.text, equals('Aarav'));
      expect(controller.jobTitleController.text, equals('VP Engineering'));
      expect(controller.sessions.length, equals(2));

      controller.jobTitleController.text = 'CTO';
      controller.emailController.text = 'aarav.new@subsyra.example';
      await controller.saveGeneral();

      expect(fakeAuth.lastUpdatePayload, isNotNull);
      expect(fakeAuth.lastUpdatePayload!['job_title'], equals('CTO'));
      expect(fakeAuth.lastUpdatePayload!.containsKey('preferences'), isFalse);
      expect(fakeAuth.lastUpdatePayload!.containsKey('notifications'), isFalse);
      expect(controller.isGeneralDirty.value, isFalse);
      expect(controller.isEmailVerified.value, isFalse);

      controller.selectedLanguage.value = 'hi';
      await controller.savePreferences();
      expect(fakeAuth.lastPreferences?.language, equals('hi'));
      expect(fakeAuth.lastPreferences?.theme, equals('light'));
      expect(controller.isPreferencesDirty.value, isFalse);

      controller.productUpdates.value = true;
      await controller.saveNotifications();
      expect(fakeAuth.lastNotifications?.productUpdates, isTrue);
      expect(controller.isNotificationsDirty.value, isFalse);

      await controller.resendEmailVerification();
      expect(controller.emailVerifyTokenController.text, equals('tok_verify_123'));
      await controller.confirmEmailVerification();
      expect(controller.isEmailVerified.value, isTrue);
    });

    test('Password update revokes other sessions and 2FA lifecycle toggles cleanly',
        () async {
      await Future<void>.delayed(Duration.zero);

      controller.currentPasswordController.text = 'OldPassword1!';
      controller.newPasswordController.text = 'NewPassword1!';
      controller.confirmPasswordController.text = 'NewPassword1!';
      await controller.updatePassword();

      expect(fakeAuth.changePasswordCalled, isTrue);
      expect(controller.sessions.length, equals(1));

      await controller.toggleTwoFactor(true);
      expect(controller.isTwoFactorSetupOpen.value, isTrue);
      expect(controller.pendingTwoFactorSecret.value, equals('JBSWY3DPEHPK3PXP'));

      controller.twoFactorCodeController.text = '123456';
      await controller.confirmEnableTwoFactor();
      expect(controller.twoFactorEnabled.value, isTrue);
      expect(controller.recoveryCodes, contains('SUB-1111-2222'));

      await controller.regenerateRecoveryCodes();
      expect(controller.recoveryCodes, equals(['SUB-9999-0001', 'SUB-9999-0002']));

      await controller.toggleTwoFactor(false);
      expect(controller.isTwoFactorDisableOpen.value, isTrue);
      controller.twoFactorDisablePasswordController.text = 'NewPassword1!';
      await controller.confirmDisableTwoFactor();
      expect(controller.twoFactorEnabled.value, isFalse);
    });

    test('Export personal data and delete account validate password and clear state',
        () async {
      await Future<void>.delayed(Duration.zero);

      await controller.exportPersonalData();
      expect(fakeAuth.exportCalled, isTrue);
      expect(controller.lastExportedJson.value, contains('aarav@subsyra.example'));

      controller.openDeleteAccountModal();
      controller.deletePasswordController.text = 'Wrong';
      await controller.confirmDeleteAccount();
      expect(fakeAuth.deleteCalled, isFalse);
      expect(controller.deletePasswordError.value, contains('Incorrect password'));

      controller.deletePasswordController.text = 'RightPassword';
      await controller.confirmDeleteAccount();
      expect(fakeAuth.deleteCalled, isTrue);
      expect(controller.isDeleteModalOpen.value, isFalse);
    });
  });

  group('ProfileScreen Widget Integration Tests', () {
    testWidgets('Renders ProfileScreen hero, tabs, and live sessions table cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Get.reset();
      Get.testMode = true;
      Get.put<GlobalController>(GlobalController());
      final fakeAuth = _FakeProfileAuthService();
      Get.put<ProfileController>(ProfileController(authService: fakeAuth));

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(body: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('Verified email'), findsOneWidget);

      await tester.tap(find.text('Sessions & devices'));
      await tester.pumpAndSettle();
      expect(find.text('Chrome on Windows'), findsOneWidget);
      expect(find.text('Safari on macOS'), findsOneWidget);

      // Tapping "Log out all other sessions" opens confirmation dialog first
      await tester.tap(find.text('Log out all other sessions'));
      await tester.pumpAndSettle();
      expect(find.text('Log out all other devices?'), findsOneWidget);

      // Cancel preserves non-current session
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Safari on macOS'), findsOneWidget);

      // Confirm logs out all non-current devices
      await tester.tap(find.text('Log out all other sessions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Log out all devices'));
      await tester.pumpAndSettle();
      expect(find.text('Safari on macOS'), findsNothing);
      expect(find.text('Chrome on Windows'), findsOneWidget);

      // Tapping "Sign out" opens confirmation dialog first
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsNothing);
    });

    testWidgets(
        'Camera button opens image picker, shows crop modal, and uploads result',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Valid 1x1 transparent PNG bytes
      final samplePng = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
      );

      Get.reset();
      Get.testMode = true;
      Get.put<GlobalController>(GlobalController());
      final fakeAuth = _FakeProfileAuthService();
      Get.put<ProfileController>(
        ProfileController(
          authService: fakeAuth,
          imagePicker: () async => PickedAvatarData(
            bytes: Uint8List.fromList(samplePng),
            filename: 'portrait.jpg',
            mimeType: 'image/jpeg',
          ),
        ),
      );

      await tester.pumpWidget(
        const GetMaterialApp(
          home: Scaffold(body: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> openCameraCropper() async {
        await tester.tap(find.byIcon(LucideIcons.camera));
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
      }

      // Tap the camera badge button
      await openCameraCropper();

      // Crop modal appears after image selection
      expect(find.text('Crop profile photo'), findsOneWidget);
      expect(find.text('Crop & save'), findsOneWidget);
      expect(find.text('Use original'), findsOneWidget);

      // Cancelling crop aborts upload
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Crop profile photo'), findsNothing);
      expect(fakeAuth.uploadedFilename, isNull);

      // Re-open via camera badge and confirm "Use original" uploads original file
      await openCameraCropper();
      await tester.tap(find.text('Use original'));
      await tester.pumpAndSettle();

      expect(fakeAuth.uploadedFilename, equals('portrait.jpg'));
      expect(fakeAuth.uploadedMimeType, equals('image/jpeg'));
      expect(fakeAuth.uploadedByteLength, equals(samplePng.length));

      // Re-open via camera badge and confirm "Crop & save" exports & uploads PNG
      fakeAuth.uploadedFilename = null;
      await openCameraCropper();
      await tester.tap(find.text('Crop & save'));
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      });
      await tester.pumpAndSettle();

      expect(fakeAuth.uploadedFilename, equals('avatar.png'));
      expect(fakeAuth.uploadedMimeType, equals('image/png'));
      expect(fakeAuth.uploadedByteLength, greaterThan(0));
      expect(GlobalController.to.localAvatarBytes.value, isNotNull);
    });
  });

  group('Session Expiration & 401 Redirect Tests', () {
    test('ApiClient detects 401 in both HTTP status and JSON body', () {
      expect(
        ApiClient.isUnauthorizedPayload(
          path: '/users/me',
          httpStatus: 200,
          body: const {
            'status': 401,
            'message': 'Your token is expired or invalid! Please login again.',
          },
        ),
        isTrue,
      );

      expect(
        ApiClient.isUnauthorizedPayload(
          path: '/plans',
          httpStatus: 401,
          body: null,
        ),
        isTrue,
      );

      expect(
        ApiClient.isUnauthorizedPayload(
          path: '/users/login',
          httpStatus: 401,
          body: const {'status': 401},
        ),
        isFalse,
      );
    });

    testWidgets(
        '401 on GET /users/me clears entire session and navigates to login',
        (tester) async {
      Get.reset();
      Get.testMode = false;

      final fakeAuth = _FakeUnauthorizedAuthService();
      final global = Get.put<GlobalController>(
        GlobalController(authService: fakeAuth),
        permanent: true,
      );
      await AppMethod.setUserToken('expired_jwt_token');
      await AppMethod.setUserEmail('saurav@subsyra.com');
      global.isAuthenticated.value = true;
      global.currentUser.value = fakeAuth.mockUser;
      Get.put<ProfileController>(
        ProfileController(authService: fakeAuth),
        permanent: true,
      );

      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: Routes.dashboard,
          getPages: [
            GetPage(
              name: Routes.dashboard,
              page: () => const Scaffold(body: Text('Dashboard Shell')),
            ),
            GetPage(
              name: Routes.login,
              page: () => const Scaffold(body: Text('Login Screen')),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dashboard Shell'), findsOneWidget);

      await global.fetchProfileDetails();
      await tester.pumpAndSettle();

      expect(AppMethod.hasToken(), isFalse);
      expect(global.isAuthenticated.value, isFalse);
      expect(global.currentUser.value, isNull);
      expect(Get.isRegistered<ProfileController>(), isFalse);
      expect(find.text('Login Screen'), findsOneWidget);
      expect(find.text('Dashboard Shell'), findsNothing);

      // Allow cooldown timer inside handleSessionExpired to complete cleanly
      await tester.pump(const Duration(milliseconds: 600));
      Get.reset();
    });
  });
}

class _FakeUnauthorizedAuthService extends _FakeProfileAuthService {
  @override
  Future<ApiResponse<UserModel>?> getCurrentUser() async {
    return const ApiResponse<UserModel>(
      success: false,
      statusCode: 401,
      message: 'Your token is expired or invalid! Please login again.',
    );
  }
}

