import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:subsyra/data/services/razorpay/razorpay_models.dart';

@JS('subsyraOpenRazorpayCheckout')
external void _subsyraOpenRazorpayCheckout(
  JSString optionsJson,
  JSFunction onSuccess,
  JSFunction onFailure,
  JSFunction onDismiss,
);

/// Opens Razorpay Standard Web Checkout (`checkout.js`) via `dart:js_interop`.
Future<RazorpayCheckoutOutcome> openPlatformRazorpayCheckout(
  RazorpayCheckoutRequest request,
) {
  final completer = Completer<RazorpayCheckoutOutcome>();

  void handleSuccess(JSString payloadJson) {
    if (completer.isCompleted) return;
    try {
      final decoded = jsonDecode(payloadJson.toDart) as Map<String, dynamic>;
      final orderId = (decoded['razorpay_order_id'] as String?) ?? request.orderId;
      final paymentId = (decoded['razorpay_payment_id'] as String?) ?? '';
      final signature = (decoded['razorpay_signature'] as String?) ?? '';
      if (paymentId.isEmpty || signature.isEmpty) {
        completer.complete(
          const RazorpayCheckoutOutcome.failure(
            RazorpayPaymentError(
              code: 'INCOMPLETE_RESPONSE',
              message: 'Razorpay returned an incomplete payment confirmation.',
            ),
          ),
        );
        return;
      }
      completer.complete(
        RazorpayCheckoutOutcome.success(
          RazorpayPaymentSuccess(
            orderId: orderId,
            paymentId: paymentId,
            signature: signature,
          ),
        ),
      );
    } catch (e) {
      completer.complete(
        RazorpayCheckoutOutcome.failure(
          RazorpayPaymentError(
            code: 'RESPONSE_PARSE_ERROR',
            message: 'Unable to parse Razorpay payment response: $e',
          ),
        ),
      );
    }
  }

  void handleFailure(JSString errorJson) {
    if (completer.isCompleted) return;
    try {
      final decoded = jsonDecode(errorJson.toDart) as Map<String, dynamic>;
      completer.complete(
        RazorpayCheckoutOutcome.failure(
          RazorpayPaymentError(
            code: (decoded['code'] as String?) ?? 'PAYMENT_FAILED',
            message:
                (decoded['description'] as String?) ??
                'Payment failed at Razorpay checkout.',
            reason: decoded['reason'] as String?,
          ),
        ),
      );
    } catch (e) {
      completer.complete(
        RazorpayCheckoutOutcome.failure(
          RazorpayPaymentError(
            code: 'PAYMENT_FAILED',
            message: 'Payment failed at Razorpay checkout: $e',
          ),
        ),
      );
    }
  }

  void handleDismiss() {
    if (completer.isCompleted) return;
    completer.complete(const RazorpayCheckoutOutcome.cancelled());
  }

  try {
    _subsyraOpenRazorpayCheckout(
      jsonEncode(request.toOptionsMap()).toJS,
      handleSuccess.toJS,
      handleFailure.toJS,
      handleDismiss.toJS,
    );
  } catch (e) {
    if (!completer.isCompleted) {
      completer.complete(
        RazorpayCheckoutOutcome.failure(
          RazorpayPaymentError(
            code: 'JS_INTEROP_ERROR',
            message: 'Could not launch Razorpay web checkout: $e',
          ),
        ),
      );
    }
  }

  return completer.future;
}

