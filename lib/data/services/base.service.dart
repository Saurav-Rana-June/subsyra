import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/app_colors.dart';

/// Base service providing shared error extraction, auth validation, and notification handlers.
abstract class BaseService {
  final Logger logger = Logger();

  /// Handles Dio exceptions, displays clean snackbars, and triggers auto logout on 401.
  void handleError(dynamic error, {String? defaultMessage}) {
    String message =
        defaultMessage ?? 'An unexpected error occurred. Please try again.';

    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode == 401) {
        // Clear session and redirect to login
        AppMethod.clearSession();
        Get.offAllNamed(Routes.login);
        Get.snackbar(
          'Session Expired',
          'Please sign in again to continue.',
          backgroundColor: AppColors.warning,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
        return;
      }

      final dynamic responseData = error.response?.data;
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
    Get.snackbar(
      'Error',
      message,
      backgroundColor: AppColors.danger,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  /// Displays a success notification banner.
  void showSuccess(String message, {String title = 'Success'}) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}
