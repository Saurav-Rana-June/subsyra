/**
 * Razorpay Web Checkout bridge for Subsyra Flutter Web.
 * Invokes window.Razorpay loaded from https://checkout.razorpay.com/v1/checkout.js
 * and marshals JSON payloads back to Dart via dart:js_interop callbacks.
 */
window.subsyraOpenRazorpayCheckout = function (
  optionsJson,
  onSuccess,
  onFailure,
  onDismiss
) {
  if (typeof window.Razorpay === 'undefined') {
    onFailure(
      JSON.stringify({
        code: 'SDK_NOT_LOADED',
        description:
          'Razorpay Checkout SDK could not be loaded. Check your network connection and try again.',
        reason: 'checkout_js_missing',
      })
    );
    return;
  }

  let options;
  try {
    options = JSON.parse(optionsJson);
  } catch (e) {
    onFailure(
      JSON.stringify({
        code: 'INVALID_OPTIONS',
        description: 'Invalid Razorpay checkout options payload.',
        reason: e && e.message ? e.message : 'json_parse_error',
      })
    );
    return;
  }

  let settled = false;

  options.handler = function (response) {
    if (settled) return;
    settled = true;
    onSuccess(
      JSON.stringify({
        razorpay_order_id: (response && response.razorpay_order_id) || '',
        razorpay_payment_id: (response && response.razorpay_payment_id) || '',
        razorpay_signature: (response && response.razorpay_signature) || '',
      })
    );
  };

  const existingModal =
    options.modal && typeof options.modal === 'object' ? options.modal : {};
  options.modal = Object.assign({}, existingModal, {
    ondismiss: function () {
      if (settled) return;
      settled = true;
      onDismiss();
    },
  });

  try {
    const rzp = new window.Razorpay(options);
    rzp.on('payment.failed', function (response) {
      if (settled) return;
      settled = true;
      const err = response && response.error ? response.error : {};
      onFailure(
        JSON.stringify({
          code: err.code ? String(err.code) : 'PAYMENT_FAILED',
          description:
            err.description ||
            'Payment failed at Razorpay checkout. Please try again.',
          reason: err.reason || '',
        })
      );
    });
    rzp.open();
  } catch (e) {
    if (settled) return;
    settled = true;
    onFailure(
      JSON.stringify({
        code: 'CHECKOUT_OPEN_ERROR',
        description:
          e && e.message
            ? e.message
            : 'Unable to open Razorpay checkout modal.',
        reason: 'open_exception',
      })
    );
  }
};

