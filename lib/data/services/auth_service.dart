import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/auth/login_response_model.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing user authentication, login requests, token caching,
/// and session lifecycle via the Subsyra Backend API.
class AuthService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  /// Authenticates user credentials with POST /api/users/login
  Future<ApiResponse<LoginResponseModel>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/users/login',
        data: {
          'email_address': email.trim(),
          'password': password,
        },
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<LoginResponseModel>.fromJson(
        rawData,
        (json) => LoginResponseModel.fromJson(
          (json as Map<String, dynamic>?) ?? {},
        ),
      );

      // Backend returns status code in payload envelope (e.g. 400 for bad password/email)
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

      // Automatically cache session tokens & user metadata
      if (apiResponse.data != null) {
        final loginData = apiResponse.data!;
        await AppMethod.setUserToken(loginData.token);
        await AppMethod.setUserId(loginData.user.id.toString());
        await AppMethod.setUserEmail(loginData.user.emailAddress);
        await AppMethod.setUserName(loginData.user.fullName);
        await AppMethod.setUserData(loginData.user.toJson());
      }

      return apiResponse;
    } catch (e) {
      logger.e('Login failed: $e');
      rethrow;
    }
  }

  /// Fetches the profile of the currently authenticated user (GET /api/users/me)
  Future<ApiResponse<UserModel>?> getCurrentUser() async {
    try {
      final response = await _apiClient.dio.get('/users/me');

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      return ApiResponse<UserModel>.fromJson(
        rawData,
        (json) => UserModel.fromJson(
          (json as Map<String, dynamic>?) ?? {},
        ),
      );
    } catch (e) {
      handleError(e);
      return null;
    }
  }

  /// Blacklists current session token on the backend and clears local storage (DELETE /api/users/logout)
  Future<bool> logout() async {
    try {
      await _apiClient.dio.delete('/users/logout');
    } catch (e) {
      logger.w('Logout API encountered error (clearing local session anyway): $e');
    } finally {
      await AppMethod.clearSession();
    }
    return true;
  }
}

