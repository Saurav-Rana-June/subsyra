import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing user subscriptions, lifecycle state changes, and proration transitions.
class SubscriptionService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  /// Fetches all subscriptions for the authenticated customer via GET /api/subscription
  Future<ApiResponse<List<SubscriptionDto>>> getMySubscriptions() async {
    try {
      final response = await _apiClient.dio.get('/subscription');

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<List<SubscriptionDto>>.fromJson(
        rawData,
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => SubscriptionDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

      return apiResponse;
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch user subscriptions');
      return ApiResponse<List<SubscriptionDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Calculates proration math for plan switch via GET /api/subscription/{id}/preview-change
  Future<ApiResponse<ProrationPreviewDto>> previewPlanChange({
    required int subscriptionId,
    required int newPlanId,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '/subscription/$subscriptionId/preview-change',
        queryParameters: {'new_plan_id': newPlanId},
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<ProrationPreviewDto>.fromJson(
        rawData,
        (json) => ProrationPreviewDto.fromJson(
          (json as Map<String, dynamic>?) ?? {},
        ),
      );

      return apiResponse;
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to calculate proration preview');
      return ApiResponse<ProrationPreviewDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Initiates plan change or scheduled downgrade via POST /api/subscription/{id}/change-plan
  Future<ApiResponse<Map<String, dynamic>>> changePlan({
    required int subscriptionId,
    required int newPlanId,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/subscription/$subscriptionId/change-plan',
        data: {'new_plan_id': newPlanId},
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      return ApiResponse<Map<String, dynamic>>.fromJson(
        rawData,
        (json) => (json as Map<String, dynamic>?) ?? {},
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to execute plan change');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Subscribes to a new plan via POST /api/subscription
  Future<ApiResponse<SubscriptionDto>> createSubscription({
    required int planId,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/subscription',
        data: {'plan_id': planId},
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<SubscriptionDto>.fromJson(
        rawData,
        (json) => SubscriptionDto.fromJson(
          (json as Map<String, dynamic>?) ?? {},
        ),
      );

      return apiResponse;
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to create subscription');
      return ApiResponse<SubscriptionDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }
}

