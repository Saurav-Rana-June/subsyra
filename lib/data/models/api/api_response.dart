/// Standard API response wrapper for network operations across Subsyra.
class ApiResponse<T> {
  const ApiResponse({
    this.success = false,
    this.message,
    this.data,
    this.statusCode,
    this.errors,
  });

  final bool success;
  final String? message;
  final T? data;
  final int? statusCode;
  final dynamic errors;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json)? fromJsonT,
  ) {
    final dynamic rawStatus = json['status'];
    final int? code = rawStatus is int
        ? rawStatus
        : (json['status_code'] as int? ?? json['statusCode'] as int?);
    final bool isSuccess = json['success'] as bool? ??
        (code != null ? (code >= 200 && code < 300) : rawStatus == 'success');

    return ApiResponse<T>(
      success: isSuccess,
      message: json['message'] as String?,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
      statusCode: code,
      errors: json['errors'] ?? json['detail'],
    );
  }

  Map<String, dynamic> toJson(Object? Function(T value)? toJsonT) {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null && toJsonT != null) 'data': toJsonT(data as T),
      if (statusCode != null) 'status_code': statusCode,
      if (errors != null) 'errors': errors,
    };
  }

  ApiResponse<T> copyWith({
    bool? success,
    String? message,
    T? data,
    int? statusCode,
    dynamic errors,
  }) {
    return ApiResponse<T>(
      success: success ?? this.success,
      message: message ?? this.message,
      data: data ?? this.data,
      statusCode: statusCode ?? this.statusCode,
      errors: errors ?? this.errors,
    );
  }
}
