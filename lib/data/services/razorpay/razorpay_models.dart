/// Request options passed to Razorpay Standard Checkout across Web and Mobile.
class RazorpayCheckoutRequest {
  const RazorpayCheckoutRequest({
    required this.keyId,
    required this.orderId,
    required this.amountPaise,
    this.currency = 'INR',
    this.name = 'Subsyra',
    this.description = 'Subscription Payment',
    this.prefillName,
    this.prefillEmail,
    this.prefillContact,
    this.notes,
    this.themeColor = '#0F172A',
  });

  final String keyId;
  final String orderId;
  final int amountPaise;
  final String currency;
  final String name;
  final String description;
  final String? prefillName;
  final String? prefillEmail;
  final String? prefillContact;
  final Map<String, dynamic>? notes;
  final String themeColor;

  /// Converts request into Razorpay standard options dictionary.
  Map<String, dynamic> toOptionsMap() {
    final prefill = <String, dynamic>{
      if (prefillName != null && prefillName!.trim().isNotEmpty)
        'name': prefillName!.trim(),
      if (prefillEmail != null && prefillEmail!.trim().isNotEmpty)
        'email': prefillEmail!.trim(),
      if (prefillContact != null && prefillContact!.trim().isNotEmpty)
        'contact': prefillContact!.trim(),
    };

    return <String, dynamic>{
      'key': keyId,
      'amount': amountPaise,
      'currency': currency,
      'order_id': orderId,
      'name': name,
      'description': description,
      if (prefill.isNotEmpty) 'prefill': prefill,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      'theme': <String, dynamic>{'color': themeColor},
    };
  }
}

/// Cryptographic payment tokens returned by Razorpay upon user authorization.
class RazorpayPaymentSuccess {
  const RazorpayPaymentSuccess({
    required this.orderId,
    required this.paymentId,
    required this.signature,
  });

  final String orderId;
  final String paymentId;
  final String signature;
}

/// Normalized Razorpay checkout failure details.
class RazorpayPaymentError {
  const RazorpayPaymentError({
    required this.code,
    required this.message,
    this.reason,
  });

  final String code;
  final String message;
  final String? reason;
}

/// Outcome returned when a Razorpay checkout sheet closes.
enum RazorpayCheckoutOutcomeStatus { success, failure, cancelled }

/// Complete outcome wrapper returned by [RazorpayCheckoutService.openCheckout].
class RazorpayCheckoutOutcome {
  const RazorpayCheckoutOutcome._({
    required this.status,
    this.successData,
    this.error,
  });

  const RazorpayCheckoutOutcome.success(RazorpayPaymentSuccess data)
    : this._(
        status: RazorpayCheckoutOutcomeStatus.success,
        successData: data,
      );

  const RazorpayCheckoutOutcome.failure(RazorpayPaymentError error)
    : this._(
        status: RazorpayCheckoutOutcomeStatus.failure,
        error: error,
      );

  const RazorpayCheckoutOutcome.cancelled()
    : this._(status: RazorpayCheckoutOutcomeStatus.cancelled);

  final RazorpayCheckoutOutcomeStatus status;
  final RazorpayPaymentSuccess? successData;
  final RazorpayPaymentError? error;

  bool get isSuccess => status == RazorpayCheckoutOutcomeStatus.success;
  bool get isCancelled => status == RazorpayCheckoutOutcomeStatus.cancelled;
  bool get isFailure => status == RazorpayCheckoutOutcomeStatus.failure;
}

