import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/auth/login_response_model.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing authentication, profile details, security credentials,
/// 2FA, preferences, notifications, sessions, data export, and account deletion.
class AuthService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map<String, dynamic> ? data : const <String, dynamic>{};

  Future<void> _cacheUser(UserModel user) async {
    await AppMethod.setUserId(user.id.toString());
    await AppMethod.setUserEmail(user.emailAddress);
    await AppMethod.setUserName(user.fullName);
    await AppMethod.setUserData(user.toJson());
    await AppMethod.setUserRole(user.role.value);
  }

  Future<void> _persistLoginSession(LoginResponseModel loginData) async {
    if (loginData.token.isNotEmpty) {
      await AppMethod.setUserToken(loginData.token);
      await _cacheUser(loginData.user);
    }
  }

  Future<ApiResponse<T>> _execute<T>(
    Future<Response> Function() requestFn, {
    T Function(Object? json)? parser,
    bool showErrorSnackbar = false,
    String? defaultErrorMessage,
  }) async {
    if (isPrototypeMode) {
      return prototypeMutationOk<T>();
    }
    try {
      final response = await requestFn();
      final parsed = ApiResponse<T>.fromJson(_asMap(response.data), parser);
      if (parsed.statusCode == 401) {
        handleError(
          DioException(
            requestOptions: response.requestOptions,
            response: Response(
              requestOptions: response.requestOptions,
              statusCode: 401,
              data: response.data,
            ),
          ),
        );
      }
      return parsed;
    } catch (e) {
      if (showErrorSnackbar) {
        handleError(e, defaultMessage: defaultErrorMessage);
      } else {
        logger.e('AuthService error: $e');
      }
      String errMsg = defaultErrorMessage ?? 'Request failed. Please try again.';
      int? statusCode;
      if (e is DioException) {
        statusCode = e.response?.statusCode;
        final body = e.response?.data;
        if (body is Map<String, dynamic> && body['message'] != null) {
          errMsg = body['message'].toString();
        } else if (body is Map<String, dynamic> && body['detail'] != null) {
          errMsg = body['detail'].toString();
        } else if (e.message != null && e.message!.isNotEmpty) {
          errMsg = e.message!;
        }
      }
      return ApiResponse<T>(
        success: false,
        statusCode: statusCode,
        message: errMsg,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Authentication
  // ---------------------------------------------------------------------------
  /// Authenticates user credentials with POST /api/users/login.
  Future<ApiResponse<LoginResponseModel>> login({
    required String email,
    required String password,
  }) async {
    if (isPrototypeMode) {
      final loginData = PrototypeMode.loginResponseFor(email);
      await _persistLoginSession(loginData);
      return ApiResponse<LoginResponseModel>(
        success: true,
        statusCode: 200,
        message: 'Signed in (prototype).',
        data: loginData,
      );
    }
    try {
      final response = await _apiClient.dio.post(
        '/users/login',
        data: {
          'email_address': email.trim(),
          'password': password,
        },
      );

      final apiResponse = ApiResponse<LoginResponseModel>.fromJson(
        _asMap(response.data),
        (json) => LoginResponseModel.fromJson(_asMap(json)),
      );

      final int statusCode = apiResponse.statusCode ?? response.statusCode ?? 200;
      if (statusCode >= 400 || !apiResponse.success) {
        final errorMsg = apiResponse.message ?? 'Invalid email or password';
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: errorMsg,
          message: errorMsg,
        );
      }

      if (apiResponse.data != null && !apiResponse.data!.requires2fa) {
        await _persistLoginSession(apiResponse.data!);
      }

      return apiResponse;
    } catch (e) {
      logger.e('Login failed: $e');
      rethrow;
    }
  }

  /// Completes 2FA login challenge via POST /api/users/login/2fa.
  Future<ApiResponse<LoginResponseModel>> verifyLoginTwoFactor({
    required String challengeToken,
    required String code,
  }) async {
    if (isPrototypeMode) {
      final loginData = PrototypeMode.loginResponseFor(
        AppMethod.getUserEmail() ?? 'admin@subsyra.demo',
      );
      await _persistLoginSession(loginData);
      return ApiResponse<LoginResponseModel>(
        success: true,
        statusCode: 200,
        data: loginData,
      );
    }
    final res = await _execute<LoginResponseModel>(
      () => _apiClient.dio.post(
        '/users/login/2fa',
        data: {
          'challenge_token': challengeToken,
          'code': code.trim(),
        },
      ),
      parser: (json) => LoginResponseModel.fromJson(_asMap(json)),
    );
    if (res.success && res.data != null) {
      await _persistLoginSession(res.data!);
    }
    return res;
  }

  /// Fetches the profile of the currently authenticated user (GET /api/users/me).
  Future<ApiResponse<UserModel>?> getCurrentUser() async {
    if (isPrototypeMode) {
      final cached = AppMethod.getUserData();
      if (cached != null) {
        final user = UserModel.fromJson(cached);
        return ApiResponse<UserModel>(
          success: true,
          statusCode: 200,
          data: user,
        );
      }
      final email = AppMethod.getUserEmail() ?? 'admin@subsyra.demo';
      final user = PrototypeMode.userForLogin(email);
      await _cacheUser(user);
      return ApiResponse<UserModel>(
        success: true,
        statusCode: 200,
        data: user,
      );
    }
    try {
      final response = await _apiClient.dio.get('/users/me');
      final apiResponse = ApiResponse<UserModel>.fromJson(
        _asMap(response.data),
        (json) => UserModel.fromJson(_asMap(json)),
      );
      if (apiResponse.success && apiResponse.data != null) {
        await _cacheUser(apiResponse.data!);
      }
      return apiResponse;
    } catch (e) {
      handleError(e);
      return null;
    }
  }

  /// Blacklists current session token on the backend and clears local storage.
  Future<bool> logout() async {
    if (isPrototypeMode) {
      await AppMethod.clearSession();
      return true;
    }
    try {
      await _apiClient.dio.delete('/users/logout');
    } catch (e) {
      logger.w('Logout API encountered error (clearing local session anyway): $e');
    } finally {
      await AppMethod.clearSession();
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Profile & Avatar Management
  // ---------------------------------------------------------------------------
  /// Updates personal info, avatar tone, preferences, and/or notifications via PATCH /api/users/me.
  Future<ApiResponse<UserModel>> updateProfile(
    Map<String, dynamic> payload,
  ) async {
    final res = await _execute<UserModel>(
      () => _apiClient.dio.patch('/users/me', data: payload),
      parser: (json) => UserModel.fromJson(_asMap(json)),
    );
    if (res.success && res.data != null) {
      await _cacheUser(res.data!);
    }
    return res;
  }

  /// Uploads a multipart profile picture via POST /api/users/me/profile-picture.
  Future<ApiResponse<UserModel>> uploadProfilePicture({
    required List<int> bytes,
    required String filename,
    required String mimeType,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        bytes,
        filename: filename,
        contentType: DioMediaType.parse(mimeType),
      ),
    });

    final res = await _execute<UserModel>(
      () => _apiClient.dio.post('/users/me/profile-picture', data: formData),
      parser: (json) => UserModel.fromJson(_asMap(json)),
    );
    if (res.success && res.data != null) {
      await _cacheUser(res.data!);
    }
    return res;
  }

  /// Removes current user's profile picture via DELETE /api/users/me/profile-picture.
  Future<ApiResponse<UserModel>> deleteProfilePicture() async {
    final res = await _execute<UserModel>(
      () => _apiClient.dio.delete('/users/me/profile-picture'),
      parser: (json) => UserModel.fromJson(_asMap(json)),
    );
    if (res.success && res.data != null) {
      await _cacheUser(res.data!);
    }
    return res;
  }

  /// Resends email verification token via POST /api/users/me/email-verification/resend.
  Future<ApiResponse<Map<String, dynamic>>> resendEmailVerification() {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.post('/users/me/email-verification/resend'),
      parser: _asMap,
    );
  }

  /// Confirms email verification token via POST /api/users/me/email-verification/confirm.
  Future<ApiResponse<UserModel>> confirmEmailVerification(String token) async {
    final res = await _execute<UserModel>(
      () => _apiClient.dio.post(
        '/users/me/email-verification/confirm',
        data: {'token': token.trim()},
      ),
      parser: (json) => UserModel.fromJson(_asMap(json)),
    );
    if (res.success && res.data != null) {
      await _cacheUser(res.data!);
    }
    return res;
  }

  // ---------------------------------------------------------------------------
  // Security: Password & Two-Factor Authentication
  // ---------------------------------------------------------------------------
  /// Updates account password and revokes other active sessions.
  Future<ApiResponse<Map<String, dynamic>>> changePassword({
    required String currentPassword,
    required String newPassword,
    String? confirmPassword,
  }) {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.post(
        '/users/me/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
          if (confirmPassword != null) 'confirm_password': confirmPassword,
        },
      ),
      parser: _asMap,
    );
  }

  /// Initializes 2FA TOTP secret via POST /api/users/me/2fa/setup.
  Future<ApiResponse<Map<String, dynamic>>> setupTwoFactor() {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.post('/users/me/2fa/setup'),
      parser: _asMap,
    );
  }

  /// Verifies TOTP code and enables 2FA via POST /api/users/me/2fa/enable.
  Future<ApiResponse<Map<String, dynamic>>> enableTwoFactor({
    required String code,
    String? secret,
  }) {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.post(
        '/users/me/2fa/enable',
        data: {
          'code': code.trim(),
          if (secret != null) 'secret': secret,
        },
      ),
      parser: _asMap,
    );
  }

  /// Disables 2FA after verifying password or 2FA code via POST /api/users/me/2fa/disable.
  Future<ApiResponse<Map<String, dynamic>>> disableTwoFactor({
    String? password,
    String? code,
  }) {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.post(
        '/users/me/2fa/disable',
        data: {
          if (password != null) 'password': password,
          if (code != null) 'code': code.trim(),
        },
      ),
      parser: _asMap,
    );
  }

  /// Fetches masked 2FA recovery code hints via GET /api/users/me/2fa/recovery-codes.
  Future<ApiResponse<Map<String, dynamic>>> getRecoveryCodes() {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.get('/users/me/2fa/recovery-codes'),
      parser: _asMap,
    );
  }

  /// Regenerates one-time 2FA recovery codes via POST /api/users/me/2fa/recovery-codes/regenerate.
  Future<ApiResponse<Map<String, dynamic>>> regenerateRecoveryCodes() {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.post('/users/me/2fa/recovery-codes/regenerate'),
      parser: _asMap,
    );
  }

  // ---------------------------------------------------------------------------
  // Preferences & Notifications
  // ---------------------------------------------------------------------------
  Future<ApiResponse<UserPreferencesModel>> getPreferences() {
    return _execute<UserPreferencesModel>(
      () => _apiClient.dio.get('/users/me/preferences'),
      parser: (json) => UserPreferencesModel.fromJson(_asMap(json)),
    );
  }

  Future<ApiResponse<UserPreferencesModel>> updatePreferences(
    UserPreferencesModel prefs,
  ) {
    return _execute<UserPreferencesModel>(
      () => _apiClient.dio.put('/users/me/preferences', data: prefs.toJson()),
      parser: (json) => UserPreferencesModel.fromJson(_asMap(json)),
    );
  }

  Future<ApiResponse<UserNotificationsModel>> getNotificationPreferences() {
    return _execute<UserNotificationsModel>(
      () => _apiClient.dio.get('/users/me/notifications'),
      parser: (json) => UserNotificationsModel.fromJson(_asMap(json)),
    );
  }

  Future<ApiResponse<UserNotificationsModel>> updateNotificationPreferences(
    UserNotificationsModel notifications,
  ) {
    return _execute<UserNotificationsModel>(
      () => _apiClient.dio.put(
        '/users/me/notifications',
        data: notifications.toJson(),
      ),
      parser: (json) => UserNotificationsModel.fromJson(_asMap(json)),
    );
  }

  // ---------------------------------------------------------------------------
  // Active Sessions & Devices
  // ---------------------------------------------------------------------------
  Future<ApiResponse<List<UserSessionItemModel>>> getSessions() {
    return _execute<List<UserSessionItemModel>>(
      () => _apiClient.dio.get('/users/me/sessions'),
      parser: (json) {
        final map = _asMap(json);
        final list = map['sessions'] as List<dynamic>? ?? const [];
        return list
            .map((e) => UserSessionItemModel.fromJson(_asMap(e)))
            .toList();
      },
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> revokeSession(int sessionId) {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.delete('/users/me/sessions/$sessionId'),
      parser: _asMap,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> revokeOtherSessions() {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.delete('/users/me/sessions/others'),
      parser: _asMap,
    );
  }

  // ---------------------------------------------------------------------------
  // Danger Zone: Export & Account Deletion
  // ---------------------------------------------------------------------------
  Future<ApiResponse<Map<String, dynamic>>> exportPersonalData() {
    return _execute<Map<String, dynamic>>(
      () => _apiClient.dio.get('/users/me/export'),
      parser: _asMap,
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> deleteAccount({
    required String password,
    String? reason,
  }) async {
    final res = await _execute<Map<String, dynamic>>(
      () => _apiClient.dio.delete(
        '/users/me',
        data: {
          'password': password,
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        },
      ),
      parser: _asMap,
    );
    if (res.success) {
      await AppMethod.clearSession();
    }
    return res;
  }
}
