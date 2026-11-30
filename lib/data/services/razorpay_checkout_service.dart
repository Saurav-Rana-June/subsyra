import 'package:get/get.dart';
import 'package:subsyra/config.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/services/razorpay/razorpay_models.dart';
import 'package:subsyra/data/services/razorpay/razorpay_platform_stub.dart'
    if (dart.library.js_interop) 'package:subsyra/data/services/razorpay/razorpay_platform_web.dart'
    if (dart.library.io) 'package:subsyra/data/services/razorpay/razorpay_platform_mobile.dart'
    as platform_adapter;
import 'package:subsyra/data/services/subscription_service.dart';

export 'package:subsyra/data/services/razorpay/razorpay_models.dart';

/// Combined result of launching Razorpay Checkout and verifying payment with the backend.
class RazorpayVerifyResult {
  const RazorpayVerifyResult({
    required this.isVerified,
    this.isCancelled = false,
    this.errorMessage,
    this.verifyData,
  });

  final bool isVerified;
  final bool isCancelled;
  final String? errorMessage;
  final Map<String, dynamic>? verifyData;
}

/// Cross-platform Razorpay SDK orchestrator supporting Flutter Web (`checkout.js`)
/// and Mobile Android/iOS (`razorpay_flutter`) with shared backend verification.
class RazorpayCheckoutService {
  /// Opens the platform-appropriate Razorpay checkout UI and awaits completion.
  Future<RazorpayCheckoutOutcome> openCheckout(
    RazorpayCheckoutRequest request,
  ) {
    return platform_adapter.openPlatformRazorpayCheckout(request);
  }

  /// Extracts a [RazorpayCheckoutRequest] from backend `/payments/checkout` or
  /// `/subscription/{id}/change-plan` response payloads and attaches logged-in user prefill.
  RazorpayCheckoutRequest? buildRequestFromCheckoutData(
    Map<String, dynamic> data, {
    String description = 'Subscription Payment',
    int? amountOverridePaise,
    Map<String, dynamic>? notes,
  }) {
    final keyId = (data['razorpay_key_id'] as String?)?.trim() ?? '';
    final orderId = (data['razorpay_order_id'] as String?)?.trim() ?? '';
    if (keyId.isEmpty || orderId.isEmpty) {
      return null;
    }

    final rawAmount =
        amountOverridePaise ??
        data['amount'] ??
        data['prorated_amount'] ??
        0;
    final amountPaise = rawAmount is num ? rawAmount.toInt() : 0;
    if (amountPaise <= 0) {
      return null;
    }

    final currency = (data['currency'] as String?)?.trim();

    String? prefillName = AppMethod.getUserName();
    String? prefillEmail = AppMethod.getUserEmail();
    String? prefillContact;

    if (Get.isRegistered<GlobalController>()) {
      final user = Get.find<GlobalController>().currentUser.value;
      if (user != null) {
        if (user.fullName.trim().isNotEmpty) {
          prefillName = user.fullName.trim();
        }
        if (user.emailAddress.trim().isNotEmpty) {
          prefillEmail = user.emailAddress.trim();
        }
        if (user.mobileNumber.trim().isNotEmpty) {
          prefillContact = user.mobileNumber.trim();
        }
      }
    }

    return RazorpayCheckoutRequest(
      keyId: keyId,
      orderId: orderId,
      amountPaise: amountPaise,
      currency: (currency != null && currency.isNotEmpty) ? currency : 'INR',
      description: description,
      prefillName: prefillName,
      prefillEmail: prefillEmail,
      prefillContact: prefillContact,
      notes: <String, dynamic>{
        if (data['subscription_id'] != null)
          'subscription_id': data['subscription_id'].toString(),
        if (data['payment_id'] != null)
          'payment_id': data['payment_id'].toString(),
        ...?notes,
      },
    );
  }

  /// Launches Razorpay checkout for [checkoutData] and verifies the signature
  /// via [SubscriptionService.verifyPayment] when payment succeeds.
  Future<RazorpayVerifyResult> openAndVerifyCheckout({
    required Map<String, dynamic> checkoutData,
    required SubscriptionService subscriptionService,
    String description = 'Subscription Payment',
    int? amountOverridePaise,
    Map<String, dynamic>? notes,
  }) async {
    if (AppConfig.prototypeMode) {
      return const RazorpayVerifyResult(
        isVerified: true,
        verifyData: <String, dynamic>{},
      );
    }
    final request = buildRequestFromCheckoutData(
      checkoutData,
      description: description,
      amountOverridePaise: amountOverridePaise,
      notes: notes,
    );

    if (request == null) {
      return const RazorpayVerifyResult(
        isVerified: false,
        errorMessage: 'Incomplete Razorpay order details returned by server.',
      );
    }

    final outcome = await openCheckout(request);

    if (outcome.isCancelled) {
      return const RazorpayVerifyResult(
        isVerified: false,
        isCancelled: true,
        errorMessage: 'Payment cancelled before completion.',
      );
    }

    if (outcome.isFailure || outcome.successData == null) {
      return RazorpayVerifyResult(
        isVerified: false,
        errorMessage:
            outcome.error?.message ?? 'Payment failed at Razorpay checkout.',
      );
    }

    final payment = outcome.successData!;
    final verifyResponse = await subscriptionService.verifyPayment(
      razorpayOrderId: payment.orderId.isNotEmpty
          ? payment.orderId
          : request.orderId,
      razorpayPaymentId: payment.paymentId,
      razorpaySignature: payment.signature,
    );

    if (!verifyResponse.success) {
      return RazorpayVerifyResult(
        isVerified: false,
        errorMessage:
            verifyResponse.message ?? 'Payment signature verification failed.',
      );
    }

    return RazorpayVerifyResult(
      isVerified: true,
      verifyData: verifyResponse.data,
    );
  }
}

