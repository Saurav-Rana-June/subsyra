import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/dashboard/dashboard_dto.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing unified dashboard metrics, KPI tracking, and subscription distribution
/// for both Admin and Customer roles.
class DashboardService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  /// Fetches complete aggregated dashboard dataset via GET /api/dashboard
  Future<ApiResponse<DashboardDataDto>> getDashboardData({
    String period = 'Last 30 Days',
    String? planFilter,
    String? statusFilter,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<DashboardDataDto>();
    }
    try {
      final queryParams = <String, dynamic>{
        'period': period,
        if (planFilter != null && planFilter != 'Plan' && planFilter != 'All Plans')
          'plan_filter': planFilter,
        if (statusFilter != null && statusFilter != 'All')
          'status_filter': statusFilter,
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await _apiClient.dio.get(
        '/dashboard',
        queryParameters: queryParams,
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<DashboardDataDto>.fromJson(
        rawData,
        (json) => DashboardDataDto.fromJson(
          (json as Map<String, dynamic>?) ?? {},
        ),
      );

      return apiResponse;
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to load dashboard data');
      return ApiResponse<DashboardDataDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }
}

