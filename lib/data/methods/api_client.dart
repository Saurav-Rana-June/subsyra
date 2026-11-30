import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:logger/logger.dart';
import 'package:subsyra/config.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/infrastructure/environment/environment.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Centralized HTTP client wrapping Dio with authentication interceptors,
/// timeouts, error handling, and response parsing.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Environment.baseUrl,
        connectTimeout: Environment.connectTimeout,
        receiveTimeout: Environment.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (AppConfig.prototypeMode) {
            return handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.cancel,
                error: const PrototypeModeNetworkBlocked(),
                message: 'Prototype mode: network requests are disabled.',
              ),
            );
          }
          final token = AppMethod.getUserToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          _logger.d('🌐 [DIO Request] ${options.method} ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.d(
            '✅ [DIO Response] ${response.statusCode} from ${response.requestOptions.uri}',
          );
          if (isUnauthorizedPayload(
            path: response.requestOptions.path,
            httpStatus: response.statusCode,
            body: response.data,
          )) {
            final body = response.data as Map<String, dynamic>;
            unawaited(
              handleUnauthorizedSession(
                message: body['message']?.toString(),
              ),
            );
          }
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          _logger.e(
            '❌ [DIO Error] ${error.response?.statusCode}: ${error.message} on ${error.requestOptions.uri}',
          );
          if (isUnauthorizedPayload(
            path: error.requestOptions.path,
            httpStatus: error.response?.statusCode,
            body: error.response?.data,
          )) {
            final data = error.response?.data;
            final msg = data is Map<String, dynamic>
                ? data['message']?.toString()
                : null;
            unawaited(handleUnauthorizedSession(message: msg));
          }
          return handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  static bool _isRedirectingToLogin = false;
  late final Dio _dio;
  final Logger _logger = Logger();

  Dio get dio => _dio;

  /// Returns `true` when an authenticated API indicates 401 (either via HTTP status
  /// or via the backend's enveloped JSON `{"status": 401}`).
  static bool isUnauthorizedPayload({
    required String path,
    int? httpStatus,
    dynamic body,
  }) {
    final normalizedPath = path.toLowerCase();
    if (normalizedPath.endsWith('/users/login') ||
        normalizedPath.endsWith('/users/login/2fa') ||
        normalizedPath.endsWith('/users/register')) {
      return false;
    }
    if (httpStatus == 401) return true;
    if (body is Map<String, dynamic> && body['status'] == 401) return true;
    return false;
  }

  /// Centralized handler invoked whenever a 401 token-expired/invalid response arrives.
  static Future<void> handleUnauthorizedSession({String? message}) async {
    if (Get.isRegistered<GlobalController>()) {
      await GlobalController.to.handleSessionExpired(message: message);
      return;
    }

    if (_isRedirectingToLogin) return;
    _isRedirectingToLogin = true;
    try {
      final wasOutsideLogin = Get.currentRoute != Routes.login;
      await AppMethod.clearSession();
      if (wasOutsideLogin) {
        CustomSnackbar.showWarning(
          title: 'Session Expired',
          message: message ?? 'Please sign in again to continue.',
        );
        if (Get.key.currentState != null) {
          Get.offAllNamed(Routes.login);
        }
      }
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        _isRedirectingToLogin = false;
      });
    }
  }

  /// Executes an API request and passes the response body through a parser closure.
  Future<T?> request<T>(
    Future<Response> Function(Dio dio) requestFn, {
    T Function(dynamic json)? parser,
  }) async {
    if (AppConfig.prototypeMode) {
      return null;
    }
    try {
      final response = await requestFn(_dio);
      if (parser != null) {
        return parser(response.data);
      }
      return response.data as T?;
    } on DioException catch (e) {
      _logger.e('API Request Exception: ${e.message}');
      rethrow;
    } catch (e) {
      _logger.e('Unexpected API Error: $e');
      rethrow;
    }
  }
}
