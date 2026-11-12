import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/enums/user_role.enum.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/auth/user_model.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/services/plan_pricing_service.dart';
import 'package:subsyra/data/services/razorpay_checkout_service.dart';
import 'package:subsyra/data/services/subscription_service.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/payment/controllers/payment.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';

class _FakePlanPricingService extends PlanPricingService {
  int getActivePlansCalls = 0;

  @override
  Future<ApiResponse<List<PlanPricingDto>>> getActivePlans({
    String? interval,
  }) async {
    getActivePlansCalls++;
    return const ApiResponse<List<PlanPricingDto>>(
      success: true,
      data: [
        PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'month',
        ),
        PlanPricingDto(
          id: 3,
          name: 'Enterprise',
          priceAmount: 499900,
          billingInterval: 'month',
        ),
      ],
    );
  }
}

class _FakeDashboardController extends DashboardController {
  int fetchCalls = 0;
  bool? lastSilent;

  @override
  Future<void> fetchDashboardData({bool silent = false}) async {
    fetchCalls++;
    lastSilent = silent;
  }
}

class _FakeSubscriptionsController extends SubscriptionsController {
  int fetchCalls = 0;

  @override
  Future<void> fetchSubscriptions({bool silent = false}) async {
    fetchCalls++;
  }
}

class _FakeInvoicesController extends InvoicesController {
  int fetchCalls = 0;

  @override
  Future<void> fetchInvoicesData({bool silent = false}) async {
    fetchCalls++;
  }
}

class _FakeRazorpayCheckoutService extends RazorpayCheckoutService {
  _FakeRazorpayCheckoutService(this.nextOutcome);

  RazorpayCheckoutOutcome nextOutcome;
  final List<RazorpayCheckoutRequest> capturedRequests = [];

  @override
  Future<RazorpayCheckoutOutcome> openCheckout(
    RazorpayCheckoutRequest request,
  ) async {
    capturedRequests.add(request);
    return nextOutcome;
  }
}

class _FakeSubscriptionService extends SubscriptionService {
  int checkoutCalls = 0;
  int changePlanCalls = 0;
  int verifyCalls = 0;
  int fetchSubCalls = 0;
  Map<String, String>? lastVerified;
  bool verifyShouldSucceed = true;
  SubscriptionDto? activeSubToReturn;

  @override
  Future<ApiResponse<List<SubscriptionDto>>> getMySubscriptions({
    String? status,
    String? search,
    int? userId,
    bool allUsers = false,
  }) async {
    fetchSubCalls++;
    return ApiResponse<List<SubscriptionDto>>(
      success: true,
      data: activeSubToReturn != null ? [activeSubToReturn!] : const [],
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> changePlan({
    required int subscriptionId,
    required int newPlanId,
  }) async {
    changePlanCalls++;
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      data: const {
        'subscription_id': 10,
        'payment_id': 77,
        'razorpay_order_id': 'order_upg_123',
        'razorpay_key_id': 'rzp_test_123456',
        'prorated_amount': 350000,
        'currency': 'INR',
      },
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> initiateCheckout(
    int subscriptionId,
  ) async {
    checkoutCalls++;
    return ApiResponse<Map<String, dynamic>>(
      success: true,
      data: {
        'subscription_id': subscriptionId,
        'payment_id': 88,
        'razorpay_order_id': 'order_chk_456',
        'razorpay_key_id': 'rzp_test_123456',
        'amount': 149900,
        'currency': 'INR',
      },
    );
  }

  @override
  Future<ApiResponse<Map<String, dynamic>>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    verifyCalls++;
    lastVerified = {
      'orderId': razorpayOrderId,
      'paymentId': razorpayPaymentId,
      'signature': razorpaySignature,
    };
    return ApiResponse<Map<String, dynamic>>(
      success: verifyShouldSucceed,
      message: verifyShouldSucceed
          ? 'Payment verified successfully.'
          : 'Signature mismatch',
      data: verifyShouldSucceed ? const {'status': 'ACTIVE'} : null,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    Get.reset();
    await AppMethod.clearSession();
    await AppMethod.setUserToken('test-token');
    final global = Get.put<GlobalController>(GlobalController());
    global.currentUser.value = UserModel(
      id: 1,
      fullName: 'Saurav Rana',
      emailAddress: 'saurav@subsyra.com',
      mobileNumber: '9027966724',
      role: UserRole.customer,
    );
  });

  tearDown(() async {
    await AppMethod.clearSession();
    Get.reset();
  });

  group('RazorpayCheckoutService', () {
    test('builds checkout options with logged-in user prefill', () {
      final service = RazorpayCheckoutService();
      final req = service.buildRequestFromCheckoutData({
        'subscription_id': 12,
        'payment_id': 34,
        'razorpay_order_id': 'order_abc',
        'razorpay_key_id': 'rzp_test_abc',
        'prorated_amount': 250000,
        'currency': 'INR',
      }, description: 'Upgrade to Enterprise');

      expect(req, isNotNull);
      expect(req!.orderId, 'order_abc');
      expect(req.keyId, 'rzp_test_abc');
      expect(req.amountPaise, 250000);
      expect(req.prefillName, 'Saurav Rana');
      expect(req.prefillEmail, 'saurav@subsyra.com');
      expect(req.prefillContact, '9027966724');
      expect(req.toOptionsMap()['order_id'], 'order_abc');
      expect(req.toOptionsMap()['prefill']['email'], 'saurav@subsyra.com');
    });

    test('openAndVerifyCheckout verifies payment upon Razorpay success', () async {
      final fakeSub = _FakeSubscriptionService();
      final fakeRzp = _FakeRazorpayCheckoutService(
        const RazorpayCheckoutOutcome.success(
          RazorpayPaymentSuccess(
            orderId: 'order_chk_456',
            paymentId: 'pay_999',
            signature: 'sig_xyz',
          ),
        ),
      );

      final result = await fakeRzp.openAndVerifyCheckout(
        checkoutData: const {
          'subscription_id': 12,
          'razorpay_order_id': 'order_chk_456',
          'razorpay_key_id': 'rzp_test_123',
          'amount': 149900,
          'currency': 'INR',
        },
        subscriptionService: fakeSub,
      );

      expect(result.isVerified, isTrue);
      expect(fakeSub.verifyCalls, 1);
      expect(fakeSub.lastVerified?['paymentId'], 'pay_999');
      expect(fakeSub.lastVerified?['signature'], 'sig_xyz');
    });

    test('openAndVerifyCheckout reports cancellation without calling verify', () async {
      final fakeSub = _FakeSubscriptionService();
      final fakeRzp = _FakeRazorpayCheckoutService(
        const RazorpayCheckoutOutcome.cancelled(),
      );

      final result = await fakeRzp.openAndVerifyCheckout(
        checkoutData: const {
          'razorpay_order_id': 'order_chk_456',
          'razorpay_key_id': 'rzp_test_123',
          'amount': 149900,
        },
        subscriptionService: fakeSub,
      );

      expect(result.isVerified, isFalse);
      expect(result.isCancelled, isTrue);
      expect(fakeSub.verifyCalls, 0);
    });
  });

  group('Controllers Razorpay integration', () {
    test('PlanPricingController opens Razorpay checkout and verifies upgrade', () async {
      final fakePlans = _FakePlanPricingService();
      final fakeSub = _FakeSubscriptionService();
      fakeSub.activeSubToReturn = const SubscriptionDto(
        id: 10,
        userId: 1,
        planId: 2,
        status: 'ACTIVE',
        priceAmount: 149900,
        billingInterval: 'month',
        plan: PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'month',
        ),
      );

      final fakeRzp = _FakeRazorpayCheckoutService(
        const RazorpayCheckoutOutcome.success(
          RazorpayPaymentSuccess(
            orderId: 'order_upg_123',
            paymentId: 'pay_upg_777',
            signature: 'sig_upg_888',
          ),
        ),
      );

      final fakeDashboard = Get.put<DashboardController>(_FakeDashboardController())
          as _FakeDashboardController;
      final fakeSubsController =
          Get.put<SubscriptionsController>(_FakeSubscriptionsController())
              as _FakeSubscriptionsController;
      final fakeInvoices = Get.put<InvoicesController>(_FakeInvoicesController())
          as _FakeInvoicesController;

      final controller = Get.put(
        PlanPricingController(
          planService: fakePlans,
          subscriptionService: fakeSub,
          razorpayService: fakeRzp,
        ),
      );
      controller.apiPlans.assignAll(const [
        PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'month',
        ),
        PlanPricingDto(
          id: 3,
          name: 'Enterprise',
          priceAmount: 499900,
          billingInterval: 'month',
        ),
      ]);
      controller.activeSubscription.value = fakeSub.activeSubToReturn;
      controller.modalPlanIndex.value = 2; // Enterprise

      await controller.confirmChange();

      expect(fakeSub.changePlanCalls, 1);
      expect(fakeRzp.capturedRequests.length, 1);
      expect(fakeRzp.capturedRequests.first.orderId, 'order_upg_123');
      expect(fakeRzp.capturedRequests.first.amountPaise, 350000);
      expect(fakeSub.verifyCalls, 1);
      expect(controller.notice.value?.title, 'You are now on Enterprise');
      expect(fakeSub.fetchSubCalls, 1);
      expect(fakePlans.getActivePlansCalls, 1);
      expect(fakeDashboard.fetchCalls, 1);
      expect(fakeDashboard.lastSilent, isTrue);
      expect(fakeSubsController.fetchCalls, 1);
      expect(fakeInvoices.fetchCalls, 1);
    });

    test('PlanPricingController handles Razorpay cancellation without emitting upgrade notice', () async {
      final fakeSub = _FakeSubscriptionService();
      const growthSub = SubscriptionDto(
        id: 10,
        userId: 1,
        planId: 2,
        status: 'ACTIVE',
        priceAmount: 149900,
        billingInterval: 'month',
        plan: PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'month',
        ),
      );
      fakeSub.activeSubToReturn = growthSub;

      final fakeRzp = _FakeRazorpayCheckoutService(
        const RazorpayCheckoutOutcome.cancelled(),
      );

      final controller = Get.put(
        PlanPricingController(
          subscriptionService: fakeSub,
          razorpayService: fakeRzp,
        ),
      );
      controller.apiPlans.assignAll(const [
        PlanPricingDto(
          id: 2,
          name: 'Growth',
          priceAmount: 149900,
          billingInterval: 'month',
        ),
        PlanPricingDto(
          id: 3,
          name: 'Enterprise',
          priceAmount: 499900,
          billingInterval: 'month',
        ),
      ]);
      controller.activeSubscription.value = growthSub;
      controller.modalPlanIndex.value = 2;

      await controller.confirmChange();

      expect(fakeSub.changePlanCalls, 1);
      expect(fakeRzp.capturedRequests.length, 1);
      expect(fakeSub.verifyCalls, 0);
      expect(controller.notice.value, isNull);
    });

    test('SubscriptionsController onPayNow opens Razorpay and verifies payment', () async {
      final fakeSub = _FakeSubscriptionService();
      final fakeRzp = _FakeRazorpayCheckoutService(
        const RazorpayCheckoutOutcome.success(
          RazorpayPaymentSuccess(
            orderId: 'order_chk_456',
            paymentId: 'pay_sub_111',
            signature: 'sig_sub_222',
          ),
        ),
      );

      final controller = Get.put(
        SubscriptionsController(
          subscriptionService: fakeSub,
          razorpayService: fakeRzp,
        ),
      );

      await controller.onPayNow(
        const SubscriptionItem(
          subscriptionId: 44,
          plan: 'Growth',
          id: '#SUB-44',
          customer: 'Saurav Rana',
          cadence: 'Monthly',
          price: '₹1,499 / mo',
          cycle: '12.11.2026 → 12.12.2026',
          status: 'Pending Payment',
          renew: '✓ On',
          renewColor: Color(0xFF16A34A),
          action: 'Pay Now',
        ),
      );

      expect(fakeSub.checkoutCalls, 1);
      expect(fakeRzp.capturedRequests.length, 1);
      expect(fakeRzp.capturedRequests.first.orderId, 'order_chk_456');
      expect(fakeSub.verifyCalls, 1);
      expect(fakeSub.fetchSubCalls, 1);
    });

    test('PaymentController retryPayment invokes Razorpay and verifies numeric subscription IDs', () async {
      final fakeSub = _FakeSubscriptionService();
      final fakeRzp = _FakeRazorpayCheckoutService(
        const RazorpayCheckoutOutcome.success(
          RazorpayPaymentSuccess(
            orderId: 'order_chk_456',
            paymentId: 'pay_retry_333',
            signature: 'sig_retry_444',
          ),
        ),
      );

      final controller = Get.put(
        PaymentController(
          subscriptionService: fakeSub,
          razorpayService: fakeRzp,
        ),
      );

      await controller.retryPayment(
        PaymentItem(
          id: 'PAY-99',
          providerPaymentId: '',
          providerOrderId: 'order_old',
          subscriptionId: '52',
          customerName: 'Saurav Rana',
          customerEmail: 'saurav@subsyra.com',
          amount: 1499.0,
          currency: 'INR',
          method: 'UPI',
          methodIcon: Icons.payment,
          status: 'FAILED',
          createdAt: DateTime(2026, 11, 12),
        ),
      );

      expect(fakeSub.checkoutCalls, 1);
      expect(fakeRzp.capturedRequests.length, 1);
      expect(fakeSub.verifyCalls, 1);
      expect(controller.noticeTone.value, 'success');
    });
  });
}
