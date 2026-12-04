import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing user subscriptions, lifecycle transitions, proration, and billing actions.
class SubscriptionService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map<String, dynamic> ? data : const <String, dynamic>{};

  /// Shared helper for POST subscription lifecycle actions returning an updated [SubscriptionDto].
  Future<ApiResponse<SubscriptionDto>> _postLifecycleAction({
    required int subscriptionId,
    required String actionPath,
    required String errorMessage,
    Map<String, dynamic>? body,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<SubscriptionDto>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/subscription/$subscriptionId/$actionPath',
        data: body,
      );

      return ApiResponse<SubscriptionDto>.fromJson(
        _asMap(response.data),
        (json) => SubscriptionDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: errorMessage);
      return ApiResponse<SubscriptionDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches subscriptions via GET /api/subscription with optional filters.
  Future<ApiResponse<List<SubscriptionDto>>> getMySubscriptions({
    String? status,
    String? search,
    int? userId,
    bool allUsers = false,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<SubscriptionDto>>();
    }
    try {
      final queryParams = <String, dynamic>{
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (userId != null) 'user_id': userId,
        if (allUsers) 'all_users': true,
      };

      final response = await _apiClient.dio.get(
        '/subscription',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      return ApiResponse<List<SubscriptionDto>>.fromJson(
        _asMap(response.data),
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => SubscriptionDto.fromJson(_asMap(e)))
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch subscriptions');
      return ApiResponse<List<SubscriptionDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches a single subscription by ID via GET /api/subscription/{id}.
  Future<ApiResponse<SubscriptionDto>> getSubscriptionById(
    int subscriptionId,
  ) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<SubscriptionDto>();
    }
    try {
      final response = await _apiClient.dio.get('/subscription/$subscriptionId');

      return ApiResponse<SubscriptionDto>.fromJson(
        _asMap(response.data),
        (json) => SubscriptionDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch subscription details');
      return ApiResponse<SubscriptionDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Calculates proration math for plan switch via GET /api/subscription/{id}/preview-change.
  Future<ApiResponse<ProrationPreviewDto>> previewPlanChange({
    required int subscriptionId,
    required int newPlanId,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<ProrationPreviewDto>();
    }
    try {
      final response = await _apiClient.dio.get(
        '/subscription/$subscriptionId/preview-change',
        queryParameters: {'new_plan_id': newPlanId},
      );

      return ApiResponse<ProrationPreviewDto>.fromJson(
        _asMap(response.data),
        (json) => ProrationPreviewDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to calculate proration preview');
      return ApiResponse<ProrationPreviewDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Initiates plan change or scheduled downgrade via POST /api/subscription/{id}/change-plan.
  Future<ApiResponse<Map<String, dynamic>>> changePlan({
    required int subscriptionId,
    required int newPlanId,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<Map<String, dynamic>>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/subscription/$subscriptionId/change-plan',
        data: {'new_plan_id': newPlanId},
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        _asMap(response.data),
        (json) => _asMap(json),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to execute plan change');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Subscribes to a new plan via POST /api/subscription.
  ///
  /// [userId] is honored for admin provisioning on behalf of a customer.
  Future<ApiResponse<SubscriptionDto>> createSubscription({
    required int planId,
    int? userId,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<SubscriptionDto>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/subscription',
        data: {
          'plan_id': planId,
          if (userId != null) 'user_id': userId,
        },
      );

      return ApiResponse<SubscriptionDto>.fromJson(
        _asMap(response.data),
        (json) => SubscriptionDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to create subscription');
      return ApiResponse<SubscriptionDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Cancels subscription (immediately if pending, or at period end if active).
  Future<ApiResponse<SubscriptionDto>> cancelSubscription(
    int subscriptionId,
  ) => _postLifecycleAction(
    subscriptionId: subscriptionId,
    actionPath: 'cancel',
    errorMessage: 'Failed to cancel subscription',
  );

  /// Temporarily pauses an active or trialing subscription.
  Future<ApiResponse<SubscriptionDto>> pauseSubscription(int subscriptionId) =>
      _postLifecycleAction(
        subscriptionId: subscriptionId,
        actionPath: 'pause',
        errorMessage: 'Failed to pause subscription',
      );

  /// Resumes a paused subscription back to active status.
  Future<ApiResponse<SubscriptionDto>> resumeSubscription(
    int subscriptionId,
  ) => _postLifecycleAction(
    subscriptionId: subscriptionId,
    actionPath: 'resume',
    errorMessage: 'Failed to resume subscription',
  );

  /// Cancels a scheduled plan downgrade (resets pending_plan_id to null).
  Future<ApiResponse<SubscriptionDto>> cancelDowngrade(int subscriptionId) =>
      _postLifecycleAction(
        subscriptionId: subscriptionId,
        actionPath: 'cancel-downgrade',
        errorMessage: 'Failed to cancel scheduled downgrade',
      );

  /// Reactivates a subscription pending end-of-period cancellation.
  Future<ApiResponse<SubscriptionDto>> reactivateSubscription(
    int subscriptionId,
  ) => _postLifecycleAction(
    subscriptionId: subscriptionId,
    actionPath: 'reactivate',
    errorMessage: 'Failed to reactivate subscription',
  );

  /// Initiates Razorpay payment checkout for pending or past-due subscriptions via POST /api/payments/checkout.
  Future<ApiResponse<Map<String, dynamic>>> initiateCheckout(
    int subscriptionId,
  ) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<Map<String, dynamic>>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/payments/checkout',
        data: {'subscription_id': subscriptionId},
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        _asMap(response.data),
        (json) => _asMap(json),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to initiate payment checkout');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Verifies Razorpay signature and activates or upgrades a subscription via POST /api/payments/verify.
  Future<ApiResponse<Map<String, dynamic>>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<Map<String, dynamic>>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/payments/verify',
        data: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        _asMap(response.data),
        (json) => _asMap(json),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to verify payment signature');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches payment records for a subscription via GET /api/payments.
  Future<ApiResponse<List<Map<String, dynamic>>>> getSubscriptionPayments({
    required int subscriptionId,
    String? status,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<Map<String, dynamic>>>();
    }
    try {
      final response = await _apiClient.dio.get(
        '/payments',
        queryParameters: {
          'subscription_id': subscriptionId,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );

      return ApiResponse<List<Map<String, dynamic>>>.fromJson(
        _asMap(response.data),
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => _asMap(e))
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch payment records');
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches refund ledger entries via GET /api/payments/{id}/refunds.
  Future<ApiResponse<List<Map<String, dynamic>>>> getPaymentRefunds(
    int paymentId,
  ) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<Map<String, dynamic>>>();
    }
    try {
      final response = await _apiClient.dio.get('/payments/$paymentId/refunds');

      return ApiResponse<List<Map<String, dynamic>>>.fromJson(
        _asMap(response.data),
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => _asMap(e))
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch payment refunds');
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Issues a full or partial refund for a payment via POST /api/payments/{id}/refund.
  Future<ApiResponse<Map<String, dynamic>>> issueRefund({
    required int paymentId,
    required int amountPaise,
    required String reason,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<Map<String, dynamic>>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/payments/$paymentId/refund',
        data: {'amount': amountPaise, 'reason': reason},
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        _asMap(response.data),
        (json) => _asMap(json),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to process refund');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches consolidated subscription details, invoices, payment method, and activity via GET /api/subscription/{id}/details.
  Future<ApiResponse<SubscriptionDetailsDto>> getSubscriptionDetails(
    int subscriptionId,
  ) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<SubscriptionDetailsDto>();
    }
    try {
      final response = await _apiClient.dio.get(
        '/subscription/$subscriptionId/details',
      );

      return ApiResponse<SubscriptionDetailsDto>.fromJson(
        _asMap(response.data),
        (json) => SubscriptionDetailsDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to load subscription details');
      return ApiResponse<SubscriptionDetailsDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches chronological subscription activity via GET /api/subscription/{id}/activity.
  Future<ApiResponse<List<SubscriptionActivityDto>>> getSubscriptionActivity(
    int subscriptionId,
  ) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<SubscriptionActivityDto>>();
    }
    try {
      final response = await _apiClient.dio.get(
        '/subscription/$subscriptionId/activity',
      );

      return ApiResponse<List<SubscriptionActivityDto>>.fromJson(
        _asMap(response.data),
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => SubscriptionActivityDto.fromJson(_asMap(e)))
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch subscription activity');
      return ApiResponse<List<SubscriptionActivityDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Updates the saved payment method metadata via POST /api/subscription/{id}/payment-method.
  Future<ApiResponse<PaymentMethodDto>> updatePaymentMethod({
    required int subscriptionId,
    required String methodType,
    required String label,
    String? last4,
    String? expiry,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<PaymentMethodDto>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/subscription/$subscriptionId/payment-method',
        data: {
          'method_type': methodType,
          'label': label,
          if (last4 != null && last4.isNotEmpty) 'last4': last4,
          if (expiry != null && expiry.isNotEmpty) 'expiry': expiry,
        },
      );

      return ApiResponse<PaymentMethodDto>.fromJson(
        _asMap(response.data),
        (json) => PaymentMethodDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to update payment method');
      return ApiResponse<PaymentMethodDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }
}
