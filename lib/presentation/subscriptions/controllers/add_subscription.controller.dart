import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/subscription_service.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Customer option model matching the Subsyra backend data model and trial history.
class CustomerOption {
  final int? userId;
  final String name;
  final String company;
  final String email;
  final String phone;
  final List<String> redeemed;
  final String initial;

  const CustomerOption({
    this.userId,
    required this.name,
    required this.company,
    required this.email,
    required this.phone,
    required this.redeemed,
    required this.initial,
  });
}

/// Plan option model mirroring backend PlanPricingModel.
class PlanPricingOption {
  final String id;
  final String name;
  final int monthPrice;
  final int yearPrice;
  final int trialDays;
  final String desc;
  final List<String> features;

  const PlanPricingOption({
    required this.id,
    required this.name,
    required this.monthPrice,
    required this.yearPrice,
    required this.trialDays,
    required this.desc,
    required this.features,
  });
}

/// Controller managing state, calculations, input controllers, and checkout lifecycle
/// for the Add Subscription flow.
///
/// Adheres strictly to clean_code architecture:
/// - Isolates all business calculations (taxes, discounts, renewals)
/// - Manages text controllers and resource lifecycles (`onClose`)
/// - Handles state transitions for multi-step checkout modals.
class AddSubscriptionController extends GetxController {
  final SubscriptionService _subscriptionService = SubscriptionService();

  // ---------------------------------------------------------------------------
  // Static Mock Data
  // ---------------------------------------------------------------------------
  static const List<CustomerOption> defaultCustomers = [
    CustomerOption(
      userId: 2,
      name: 'Sarah Connor',
      company: 'Acme Corp',
      email: 'sarah@acme.example',
      phone: '+91 98765 43210',
      redeemed: ['growth'],
      initial: 'A',
    ),
    CustomerOption(
      userId: 3,
      name: 'John Doe',
      company: 'Orbit Health',
      email: 'john@orbithealth.example',
      phone: '+91 98220 11223',
      redeemed: [],
      initial: 'O',
    ),
    CustomerOption(
      userId: 4,
      name: 'Priya Sharma',
      company: 'Nexa Labs',
      email: 'priya@nexalabs.example',
      phone: '+91 97110 33445',
      redeemed: ['starter', 'growth'],
      initial: 'N',
    ),
    CustomerOption(
      userId: 5,
      name: 'Marcus Vance',
      company: 'Lumina Media',
      email: 'marcus@lumina.example',
      phone: '+91 96550 55667',
      redeemed: [],
      initial: 'L',
    ),
  ];

  static const List<PlanPricingOption> defaultPlans = [
    PlanPricingOption(
      id: 'starter',
      name: 'Starter',
      monthPrice: 999,
      yearPrice: 9990,
      trialDays: 14,
      desc: 'For early-stage teams getting started with recurring billing.',
      features: [
        'Up to 3 projects',
        'Basic metrics & reports',
        'Email support',
      ],
    ),
    PlanPricingOption(
      id: 'growth',
      name: 'Growth',
      monthPrice: 2499,
      yearPrice: 24990,
      trialDays: 14,
      desc: 'Best for growing businesses needing team scale and automation.',
      features: [
        'Up to 15 projects',
        'Advanced invoice dunning',
        'Priority email & chat support',
      ],
    ),
    PlanPricingOption(
      id: 'enterprise',
      name: 'Enterprise',
      monthPrice: 4999,
      yearPrice: 49990,
      trialDays: 0,
      desc: 'For organisations that need scale and dedicated support.',
      features: [
        'Unlimited projects',
        'Unlimited team members',
        'Advanced analytics & forecasts',
        'Dedicated account manager',
      ],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Reactive States
  // ---------------------------------------------------------------------------
  final RxList<CustomerOption> customers = RxList<CustomerOption>(
    defaultCustomers,
  );
  final RxList<PlanPricingOption> plans = RxList<PlanPricingOption>(
    defaultPlans,
  );

  final RxInt customerIdx = 0.obs;
  final RxString cadence = 'month'.obs; // 'month' or 'year'
  final RxString planId = 'growth'.obs; // 'starter', 'growth', 'enterprise'

  // Modal Step: 'select' (default view), 'confirm', 'checkout', 'success'
  final RxString step = 'select'.obs;
  final RxBool hasPaymentFailed = false.obs;
  final RxBool isSubmittingSubscription = false.obs;

  final RxString customerQuery = ''.obs;
  final RxString checkoutMethod = 'upi'.obs; // 'upi', 'card', 'net'
  final RxString selectedBank = 'HDFC Bank'.obs;

  // ---------------------------------------------------------------------------
  // Text Editing Controllers
  // ---------------------------------------------------------------------------
  late final TextEditingController customerSearchCtrl;
  late final TextEditingController upiCtrl;
  late final TextEditingController cardNoCtrl;
  late final TextEditingController cardExpCtrl;
  late final TextEditingController cardCvvCtrl;

  @override
  void onInit() {
    super.onInit();
    customerSearchCtrl = TextEditingController();
    upiCtrl = TextEditingController(text: 'alex@okhdfcbank');
    cardNoCtrl = TextEditingController(text: '•••• •••• •••• 4242');
    cardExpCtrl = TextEditingController(text: '08 / 28');
    cardCvvCtrl = TextEditingController(text: '•••');
    _hydrateCustomersFromDirectory();
    _ensurePlanCatalogLoaded();
  }

  @override
  void onClose() {
    final controllers = [
      customerSearchCtrl,
      upiCtrl,
      cardNoCtrl,
      cardExpCtrl,
      cardCvvCtrl,
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in controllers) {
        c.dispose();
      }
    });
    super.onClose();
  }

  void _hydrateCustomersFromDirectory() {
    if (!Get.isRegistered<CustomersController>()) return;
    final rows = Get.find<CustomersController>().customersList;
    if (rows.isEmpty) return;
    customers.assignAll(
      rows
          .map(
            (c) => CustomerOption(
              userId: c.id,
              name: c.name,
              company: c.address.isNotEmpty ? c.address : c.name,
              email: c.email,
              phone: c.mobile,
              redeemed: const [],
              initial: c.initial,
            ),
          )
          .toList(),
    );
    customerIdx.value = 0;
  }

  Future<void> _ensurePlanCatalogLoaded() async {
    if (!Get.isRegistered<PlanPricingController>()) return;
    final pricing = Get.find<PlanPricingController>();
    if (pricing.apiPlans.isEmpty) {
      await pricing.fetchActivePlans();
    }
  }

  int? get backendPlanId {
    if (!Get.isRegistered<PlanPricingController>()) return null;
    final pricing = Get.find<PlanPricingController>();
    final tier = pricing.tiers.firstWhereOrNull((t) => t.id == planId.value);
    if (tier == null) return null;
    return pricing.isMonthly ? tier.monthlyPlanId : tier.yearlyPlanId;
  }

  bool get _canProvisionForCustomer =>
      Get.isRegistered<GlobalController>() &&
      GlobalController.to.can(AppFeature.subscriptionsCreate);

  // ---------------------------------------------------------------------------
  // Getters & Calculations
  // ---------------------------------------------------------------------------
  CustomerOption get currentCustomer => customers[customerIdx.value];

  PlanPricingOption get currentPlan =>
      plans.firstWhere((p) => p.id == planId.value, orElse: () => plans[1]);

  bool get isMonthly => cadence.value == 'month';

  int get activeBasePrice =>
      isMonthly ? currentPlan.monthPrice : currentPlan.yearPrice;

  bool get hasTrial => currentPlan.trialDays > 0;

  bool get hasRedeemedTrial =>
      hasTrial && currentCustomer.redeemed.contains(currentPlan.id);

  bool get isTrialEligible => hasTrial && !hasRedeemedTrial;

  double get trialDiscount =>
      isTrialEligible ? activeBasePrice.toDouble() : 0.0;

  double get taxableAmount => activeBasePrice - trialDiscount;

  double get gstAmount => taxableAmount * 0.18;

  double get totalDueToday => taxableAmount + gstAmount;

  double get recurringTotal => activeBasePrice * 1.18;

  String get renewalDateString {
    // Current date anchor: 27.10.2026
    final anchor = DateTime(2026, 10, 27);
    if (isTrialEligible) {
      final renewal = anchor.add(Duration(days: currentPlan.trialDays));
      return AppDateFormat.formatDate(renewal);
    }
    final renewal = isMonthly
        ? DateTime(anchor.year, anchor.month + 1, anchor.day)
        : DateTime(anchor.year + 1, anchor.month, anchor.day);
    return AppDateFormat.formatDate(renewal);
  }

  List<CustomerOption> get filteredCustomers {
    final q = customerQuery.value.trim().toLowerCase();
    if (q.isEmpty) return customers;
    return customers
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.company.toLowerCase().contains(q),
        )
        .toList();
  }

  String formatCurrency(num amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  String formatCurrencyNoDecimals(num amount) {
    return '₹${amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  void selectCustomer(int idx) {
    if (idx >= 0 && idx < customers.length) {
      customerIdx.value = idx;
    }
  }

  void reset() {
    customerIdx.value = 0;
    cadence.value = 'month';
    planId.value = 'growth';
    step.value = 'select';
    hasPaymentFailed.value = false;
    customerQuery.value = '';
    checkoutMethod.value = 'upi';
    selectedBank.value = 'HDFC Bank';
    customerSearchCtrl.clear();
    _hydrateCustomersFromDirectory();
    _ensurePlanCatalogLoaded();
  }

  void setCadence(String newCadence) {
    cadence.value = newCadence;
  }

  void selectPlan(String id) {
    planId.value = id;
  }

  void setStep(String newStep) {
    step.value = newStep;
  }

  void setCheckoutMethod(String method) {
    checkoutMethod.value = method;
  }

  void setSelectedBank(String bank) {
    selectedBank.value = bank;
  }

  void dismissPaymentFailure() {
    hasPaymentFailed.value = false;
  }

  void onProceedToConfirm() {
    hasPaymentFailed.value = false;
    step.value = 'confirm';
  }

  void onConfirmModalNext() {
    if (isTrialEligible) {
      step.value = 'success';
    } else {
      step.value = 'checkout';
    }
  }

  void onRetryPayment() {
    step.value = 'checkout';
  }

  void onCancelCheckout() {
    step.value = 'select';
    hasPaymentFailed.value = true;
  }

  void onPaySuccess() {
    step.value = 'success';
    hasPaymentFailed.value = false;
  }

  /// Builds a new SubscriptionItem based on current selections.
  SubscriptionItem buildNewSubscription() {
    final count = Get.isRegistered<SubscriptionsController>()
        ? Get.find<SubscriptionsController>().subscriptionsList.length
        : 4;
    final newId = '#SUB-${1043 + count}';
    final formattedPrice = isMonthly
        ? '₹${currentPlan.monthPrice} / mo'
        : '₹${currentPlan.yearPrice} / yr';

    return SubscriptionItem(
      plan: currentPlan.name,
      id: newId,
      customer: currentCustomer.company,
      cadence: isMonthly ? 'Monthly' : 'Annual',
      price: formattedPrice,
      cycle: isTrialEligible
          ? 'Trialing (${currentPlan.trialDays}d)'
          : (isMonthly ? '27.10.26 → 27.11.26' : '27.10.26 → 27.10.27'),
      status: isTrialEligible ? 'Trialing' : 'Active',
      renew: '✓ On',
      renewColor: AppColors.successText,
      action: 'Manage',
    );
  }

  Future<void> completeCreation({
    required bool isPaid,
    ValueChanged<SubscriptionItem>? onCreated,
    bool clearSelectionOnBack = false,
  }) async {
    if (!PrototypeMode.enabled && _canProvisionForCustomer) {
      final planIdBackend = backendPlanId;
      if (planIdBackend != null) {
        isSubmittingSubscription.value = true;
        final response = await _subscriptionService.createSubscription(
          planId: planIdBackend,
          userId: currentCustomer.userId,
        );
        isSubmittingSubscription.value = false;

        if (response.success && response.data != null) {
          final mapped = SubscriptionItem.fromDto(response.data!);
          if (onCreated != null) {
            onCreated(mapped);
          } else if (Get.isRegistered<SubscriptionsController>()) {
            await Get.find<SubscriptionsController>()
                .finalizeNewSubscription(mapped, clearSelection: clearSelectionOnBack);
          }
          return;
        }

        CustomSnackbar.showFailure(
          title: 'Subscription Failed',
          message: response.message ?? 'Unable to create subscription.',
        );
        return;
      }
    }

    final newSub = buildNewSubscription();
    if (onCreated != null) {
      onCreated(newSub);
    } else if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().addSubscription(newSub);
      if (clearSelectionOnBack) {
        Get.find<SubscriptionsController>().clearSelectedSubscription();
      }
    }
  }
}