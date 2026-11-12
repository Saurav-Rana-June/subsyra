import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:subsyra/data/services/razorpay/razorpay_models.dart';

/// Opens native Android/iOS Razorpay SDK Checkout via `razorpay_flutter`.
Future<RazorpayCheckoutOutcome> openPlatformRazorpayCheckout(
  RazorpayCheckoutRequest request,
) {
  if (defaultTargetPlatform != TargetPlatform.android &&
      defaultTargetPlatform != TargetPlatform.iOS) {
    return Future.value(
      const RazorpayCheckoutOutcome.failure(
        RazorpayPaymentError(
          code: 'UNSUPPORTED_DESKTOP_TARGET',
          message:
              'Razorpay native SDK is available on Android, iOS, and Web browsers.',
        ),
      ),
    );
  }

  final completer = Completer<RazorpayCheckoutOutcome>();
  final razorpay = Razorpay();

  void finish(RazorpayCheckoutOutcome outcome) {
    razorpay.clear();
    if (!completer.isCompleted) {
      completer.complete(outcome);
    }
  }

  razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse resp) {
    finish(
      RazorpayCheckoutOutcome.success(
        RazorpayPaymentSuccess(
          orderId: resp.orderId ?? request.orderId,
          paymentId: resp.paymentId ?? '',
          signature: resp.signature ?? '',
        ),
      ),
    );
  });

  razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse resp) {
    if (resp.code == Razorpay.PAYMENT_CANCELLED) {
      finish(const RazorpayCheckoutOutcome.cancelled());
      return;
    }
    finish(
      RazorpayCheckoutOutcome.failure(
        RazorpayPaymentError(
          code: resp.code?.toString() ?? 'PAYMENT_ERROR',
          message:
              resp.message ??
              'Payment could not be completed. Please try again.',
        ),
      ),
    );
  });

  razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse resp) {
    finish(
      RazorpayCheckoutOutcome.failure(
        RazorpayPaymentError(
          code: 'EXTERNAL_WALLET',
          message:
              'External wallet (${resp.walletName ?? 'wallet'}) selected; complete authentication to proceed.',
        ),
      ),
    );
  });

  try {
    razorpay.open(request.toOptionsMap());
  } on MissingPluginException {
    finish(
      const RazorpayCheckoutOutcome.failure(
        RazorpayPaymentError(
          code: 'MISSING_PLUGIN',
          message: 'Razorpay SDK plugin is unavailable on this runtime.',
        ),
      ),
    );
  } catch (e) {
    finish(
      RazorpayCheckoutOutcome.failure(
        RazorpayPaymentError(
          code: 'SDK_ERROR',
          message: 'Failed to open Razorpay checkout: $e',
        ),
      ),
    );
  }

  return completer.future;
}

