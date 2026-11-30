import 'dart:async';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/config.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Base service providing shared error extraction, auth validation, and notification handlers.
abstract class BaseService {
  final Logger logger = Logger();

  bool get isPrototypeMode => AppConfig.prototypeMode;

  /// Non-network response returned from service methods while [AppConfig.prototypeMode] is on.
  ApiResponse<T> skipApiInPrototypeMode<T>() {
    return ApiResponse<T>(
      success: false,
      message: PrototypeMode.skipMessage,
    );
  }

  ApiResponse<T> prototypeMutationOk<T>({
    T? data,
    String message = 'Saved (prototype — no API call).',
  }) {
    return ApiResponse<T>(
      success: true,
      statusCode: 200,
      message: message,
      data: data,
    );
  }

  /// Handles Dio exceptions, displays clean snackbars, and triggers auto logout on 401.
  void handleError(dynamic error, {String? defaultMessage}) {
    if (error is DioException &&
        error.error is PrototypeModeNetworkBlocked) {
      return;
    }
    String message =
        defaultMessage ?? 'An unexpected error occurred. Please try again.';

    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final dynamic responseData = error.response?.data;
      if (statusCode == 401 ||
          (responseData is Map<String, dynamic> &&
              responseData['status'] == 401)) {
        final authMessage = responseData is Map<String, dynamic>
            ? responseData['message']?.toString()
            : null;
        unawaited(ApiClient.handleUnauthorizedSession(message: authMessage));
        return;
      }

      if (responseData is Map<String, dynamic>) {
        message =
            responseData['detail']?.toString() ??
            responseData['message']?.toString() ??
            error.message ??
            message;
      } else if (responseData is String) {
        message = responseData;
      } else if (error.message != null) {
        message = error.message!;
      }
    }

    logger.e('Service Error: $message');
    CustomSnackbar.showFailure(
      title: 'Request Failed',
      message: message,
    );
  }

  /// Displays a success notification banner.
  void showSuccess(String message, {String title = 'Success'}) {
    CustomSnackbar.showSuccess(
      title: title,
      message: message,
    );
  }
}
