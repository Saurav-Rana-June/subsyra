import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/infrastructure/environment/environment.dart';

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
          return handler.next(response);
        },
        onError: (DioException error, handler) {
          _logger.e(
            '❌ [DIO Error] ${error.response?.statusCode}: ${error.message} on ${error.requestOptions.uri}',
          );
          return handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;
  final Logger _logger = Logger();

  Dio get dio => _dio;

  /// Executes an API request and passes the response body through a parser closure.
  Future<T?> request<T>(
    Future<Response> Function(Dio dio) requestFn, {
    T Function(dynamic json)? parser,
  }) async {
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
