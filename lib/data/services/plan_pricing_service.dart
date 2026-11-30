import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing plans, pricing catalogs, and enterprise inquiries.
class PlanPricingService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  /// Fetches active pricing plan tiers via GET /api/plans
  Future<ApiResponse<List<PlanPricingDto>>> getActivePlans({
    String? interval,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<PlanPricingDto>>();
    }
    try {
      final queryParams = <String, dynamic>{
        if (interval != null && interval.isNotEmpty) 'interval': interval,
      };

      final response = await _apiClient.dio.get(
        '/plans',
        queryParameters: queryParams,
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<List<PlanPricingDto>>.fromJson(
        rawData,
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => PlanPricingDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

      return apiResponse;
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch pricing plans');
      return ApiResponse<List<PlanPricingDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches pricing FAQs via GET /api/plans/faqs
  Future<ApiResponse<List<PlanFaqDto>>> getPlanFaqs() async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<PlanFaqDto>>();
    }
    try {
      final response = await _apiClient.dio.get('/plans/faqs');

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      return ApiResponse<List<PlanFaqDto>>.fromJson(
        rawData,
        (json) => (json as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PlanFaqDto.fromJson)
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch plan FAQs');
      return ApiResponse<List<PlanFaqDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches tier feature comparison matrix via GET /api/plans/feature-comparisons
  Future<ApiResponse<List<PlanComparisonCategoryDto>>>
  getPlanFeatureComparisons() async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<PlanComparisonCategoryDto>>();
    }
    try {
      final response = await _apiClient.dio.get('/plans/feature-comparisons');

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      return ApiResponse<List<PlanComparisonCategoryDto>>.fromJson(
        rawData,
        (json) => (json as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PlanComparisonCategoryDto.fromJson)
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch feature comparison');
      return ApiResponse<List<PlanComparisonCategoryDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Submits an enterprise contact sales inquiry via POST /api/inquiries
  Future<ApiResponse<EnterpriseInquiryResponseDto>> submitEnterpriseInquiry(
    EnterpriseInquiryRequestDto request,
  ) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<EnterpriseInquiryResponseDto>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/inquiries',
        data: request.toJson(),
      );

      final Map<String, dynamic> rawData =
          response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {};

      final apiResponse = ApiResponse<EnterpriseInquiryResponseDto>.fromJson(
        rawData,
        (json) => EnterpriseInquiryResponseDto.fromJson(
          (json as Map<String, dynamic>?) ?? {},
        ),
      );

      return apiResponse;
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to submit enterprise inquiry');
      return ApiResponse<EnterpriseInquiryResponseDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }
}

