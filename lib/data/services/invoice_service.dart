import 'package:dio/dio.dart';
import 'package:subsyra/data/methods/api_client.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/services/base.service.dart';

/// Service managing invoice listing, KPI summaries, manual creation, CSV export, and lifecycle actions.
class InvoiceService extends BaseService {
  final ApiClient _apiClient = ApiClient.instance;

  Map<String, dynamic> _asMap(dynamic data) =>
      data is Map<String, dynamic> ? data : const <String, dynamic>{};

  Map<String, dynamic> _buildFilterParams({
    int? subscriptionId,
    String? status,
    String? billingReason,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return {
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (status != null && status.isNotEmpty && status != 'All')
        'status': status,
      if (billingReason != null &&
          billingReason.isNotEmpty &&
          billingReason != 'All')
        'billing_reason': billingReason,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (startDate != null) 'start_date': startDate.toUtc().toIso8601String(),
      if (endDate != null) 'end_date': endDate.toUtc().toIso8601String(),
    };
  }

  /// Shared helper for POST invoice lifecycle mutations returning an updated [InvoiceDto].
  Future<ApiResponse<InvoiceDto>> _postInvoiceAction({
    required int invoiceId,
    required String actionPath,
    required String errorMessage,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<InvoiceDto>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/invoices/$invoiceId/$actionPath',
      );

      return ApiResponse<InvoiceDto>.fromJson(
        _asMap(response.data),
        (json) => InvoiceDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: errorMessage);
      return ApiResponse<InvoiceDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches invoices via GET /api/invoices with optional filters.
  Future<ApiResponse<List<InvoiceDto>>> getInvoices({
    int? subscriptionId,
    String? status,
    String? billingReason,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<List<InvoiceDto>>();
    }
    try {
      final params = _buildFilterParams(
        subscriptionId: subscriptionId,
        status: status,
        billingReason: billingReason,
        search: search,
        startDate: startDate,
        endDate: endDate,
      );

      final response = await _apiClient.dio.get(
        '/invoices',
        queryParameters: params.isEmpty ? null : params,
      );

      return ApiResponse<List<InvoiceDto>>.fromJson(
        _asMap(response.data),
        (json) => (json as List<dynamic>? ?? [])
            .map((e) => InvoiceDto.fromJson(_asMap(e)))
            .toList(),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch invoices');
      return ApiResponse<List<InvoiceDto>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches invoice KPI summary totals via GET /api/invoices/summary.
  Future<ApiResponse<InvoiceSummaryDto>> getInvoiceSummary({
    int? subscriptionId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<InvoiceSummaryDto>();
    }
    try {
      final params = <String, dynamic>{
        if (subscriptionId != null) 'subscription_id': subscriptionId,
        if (startDate != null) 'start_date': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'end_date': endDate.toUtc().toIso8601String(),
      };
      final response = await _apiClient.dio.get(
        '/invoices/summary',
        queryParameters: params.isEmpty ? null : params,
      );

      return ApiResponse<InvoiceSummaryDto>.fromJson(
        _asMap(response.data),
        (json) => InvoiceSummaryDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to load invoice summary');
      return ApiResponse<InvoiceSummaryDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches a single invoice via GET /api/invoices/{id}.
  Future<ApiResponse<InvoiceDto>> getInvoiceById(int invoiceId) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<InvoiceDto>();
    }
    try {
      final response = await _apiClient.dio.get('/invoices/$invoiceId');

      return ApiResponse<InvoiceDto>.fromJson(
        _asMap(response.data),
        (json) => InvoiceDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to fetch invoice details');
      return ApiResponse<InvoiceDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Creates a manual invoice (Admin only) via POST /api/invoices.
  Future<ApiResponse<InvoiceDto>> createManualInvoice({
    required int userId,
    required int subscriptionId,
    required int subtotalPaise,
    int taxAmountPaise = 0,
    String billingReason = 'MANUAL_INVOICE',
    String status = 'OPEN',
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<InvoiceDto>();
    }
    try {
      final response = await _apiClient.dio.post(
        '/invoices',
        data: {
          'user_id': userId,
          'subscription_id': subscriptionId,
          'subtotal': subtotalPaise,
          'tax_amount': taxAmountPaise,
          'billing_reason': billingReason,
          'status': status,
        },
      );

      return ApiResponse<InvoiceDto>.fromJson(
        _asMap(response.data),
        (json) => InvoiceDto.fromJson(_asMap(json)),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to create manual invoice');
      return ApiResponse<InvoiceDto>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Marks an open/draft/uncollectible invoice as PAID (Admin only).
  Future<ApiResponse<InvoiceDto>> markAsPaid(int invoiceId) =>
      _postInvoiceAction(
        invoiceId: invoiceId,
        actionPath: 'mark-paid',
        errorMessage: 'Failed to mark invoice as paid',
      );

  /// Voids an open/draft invoice (Admin only).
  Future<ApiResponse<InvoiceDto>> voidInvoice(int invoiceId) =>
      _postInvoiceAction(
        invoiceId: invoiceId,
        actionPath: 'void',
        errorMessage: 'Failed to void invoice',
      );

  /// Resends an invoice receipt to the customer via POST /api/invoices/{id}/resend.
  Future<ApiResponse<Map<String, dynamic>>> resendReceipt(int invoiceId) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<Map<String, dynamic>>();
    }
    try {
      final response = await _apiClient.dio.post('/invoices/$invoiceId/resend');

      return ApiResponse<Map<String, dynamic>>.fromJson(
        _asMap(response.data),
        (json) => _asMap(json),
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to resend invoice receipt');
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Exports filtered invoices as CSV text via GET /api/invoices/export.
  Future<ApiResponse<String>> exportCsv({
    int? subscriptionId,
    String? status,
    String? billingReason,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<String>();
    }
    try {
      final params = _buildFilterParams(
        subscriptionId: subscriptionId,
        status: status,
        billingReason: billingReason,
        search: search,
        startDate: startDate,
        endDate: endDate,
      );

      final response = await _apiClient.dio.get<String>(
        '/invoices/export',
        queryParameters: params.isEmpty ? null : params,
        options: Options(responseType: ResponseType.plain),
      );

      return ApiResponse<String>(
        success: true,
        data: response.data ?? '',
        message: 'CSV exported successfully',
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to export invoices CSV');
      return ApiResponse<String>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }

  /// Fetches printable HTML receipt via GET /api/invoices/{id}/receipt.
  Future<ApiResponse<String>> getReceiptHtml(int invoiceId) async {
    if (isPrototypeMode) {
      return skipApiInPrototypeMode<String>();
    }
    try {
      final response = await _apiClient.dio.get<String>(
        '/invoices/$invoiceId/receipt',
        options: Options(responseType: ResponseType.plain),
      );

      return ApiResponse<String>(
        success: true,
        data: response.data ?? '',
        message: 'Receipt fetched successfully',
      );
    } catch (e) {
      handleError(e, defaultMessage: 'Failed to load invoice receipt');
      return ApiResponse<String>(
        success: false,
        message: e is DioException ? e.message : e.toString(),
      );
    }
  }
}

