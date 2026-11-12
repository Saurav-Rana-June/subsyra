import 'package:subsyra/data/services/razorpay/razorpay_models.dart';

/// Fallback Razorpay adapter for platforms without Web JS interop or Mobile SDK support.
Future<RazorpayCheckoutOutcome> openPlatformRazorpayCheckout(
  RazorpayCheckoutRequest request,
) async {
  return const RazorpayCheckoutOutcome.failure(
    RazorpayPaymentError(
      code: 'UNSUPPORTED_PLATFORM',
      message:
          'Razorpay checkout is only supported on Web, Android, and iOS devices.',
    ),
  );
}

