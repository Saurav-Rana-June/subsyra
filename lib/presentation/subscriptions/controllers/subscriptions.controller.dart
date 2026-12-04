import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/razorpay_checkout_service.dart';
import 'package:subsyra/data/services/subscription_service.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/add_subscription.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscription_details.controller.dart';
import 'package:subsyra/presentation/widgets/global/issue.refund.modal.widget.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Model representing a single subscription row and its live API metadata.
class SubscriptionItem {
  final int? subscriptionId;
  final int? userId;
  final int? planId;
  final int? pendingPlanId;
  final String? pendingPlanName;
  final int rawPriceAmount;
  final String currency;
  final DateTime? currentPeriodStart;
  final DateTime? currentPeriodEnd;
  final DateTime? gracePeriodEnd;
  final DateTime? createdAt;
  final bool cancelAtPeriodEnd;
  final String? customerEmail;

  final String plan;
  final String id;
  final String customer;
  final String cadence;
  final String price;
  final String cycle;
  final String status;
  final String renew;
  final Color renewColor;
  final String action;

  const SubscriptionItem({
    this.subscriptionId,
    this.userId,
    this.planId,
    this.pendingPlanId,
    this.pendingPlanName,
    this.rawPriceAmount = 0,
    this.currency = 'INR',
    this.currentPeriodStart,
    this.currentPeriodEnd,
    this.gracePeriodEnd,
    this.createdAt,
    this.cancelAtPeriodEnd = false,
    this.customerEmail,
    required this.plan,
    required this.id,
    required this.customer,
    required this.cadence,
    required this.price,
    required this.cycle,
    required this.status,
    required this.renew,
    required this.renewColor,
    required this.action,
  });

  static const Map<String, String> _statusLabelMap = {
    'ACTIVE': 'Active',
    'TRIALING': 'Trialing',
    'PAST_DUE': 'Past Due',
    'PAUSED': 'Paused',
    'PENDING_PAYMENT': 'Pending Payment',
    'CANCELLED': 'Cancelled',
    'EXPIRED': 'Expired',
  };

  static const Map<String, String> _actionLabelMap = {
    'Active': 'Manage',
    'Trialing': 'Upgrade to Paid',
    'Past Due': 'Pay Now',
    'Paused': 'Resume',
    'Pending Payment': 'Complete Payment',
    'Cancelled': 'Reactivate',
    'Expired': 'Re-subscribe',
  };

  /// Maps a backend [SubscriptionDto] into a UI-ready [SubscriptionItem].
  factory SubscriptionItem.fromDto(SubscriptionDto dto) {
    final normalizedStatus =
        _statusLabelMap[dto.status.toUpperCase()] ?? 'Active';
    final isYearly = dto.billingInterval.toLowerCase() == 'year';
    final cadenceLabel = isYearly ? 'Annual' : 'Monthly';
    final unitSuffix = isYearly ? ' / yr' : ' / mo';
    final formattedPrice =
        '${SubscriptionsController.formatRupees(dto.priceAmount ~/ 100)}$unitSuffix';

    final startStr = SubscriptionsController.formatDate(dto.currentPeriodStart);
    final endStr = SubscriptionsController.formatDate(dto.currentPeriodEnd);
    final cycleStr = (dto.currentPeriodStart != null && dto.currentPeriodEnd != null)
        ? '$startStr → $endStr'
        : 'Not started';

    late final String renewLabel;
    late final Color renewCol;
    if (dto.cancelAtPeriodEnd && dto.currentPeriodEnd != null) {
      renewLabel = 'Cancels on $endStr';
      renewCol = AppColors.textSecondaryLight;
    } else if (normalizedStatus == 'Paused') {
      renewLabel = 'Paused';
      renewCol = AppColors.warningText;
    } else if (normalizedStatus == 'Active' ||
        normalizedStatus == 'Trialing' ||
        normalizedStatus == 'Past Due') {
      renewLabel = '✓ On';
      renewCol = AppColors.successText;
    } else {
      renewLabel = '—';
      renewCol = AppColors.textSecondaryLight;
    }

    final customerName = (dto.user?.fullName.trim().isNotEmpty == true)
        ? dto.user!.fullName
        : 'Customer #${dto.userId}';

    return SubscriptionItem(
      subscriptionId: dto.id,
      userId: dto.userId,
      planId: dto.planId,
      pendingPlanId: dto.pendingPlanId,
      pendingPlanName: dto.pendingPlan?.name,
      rawPriceAmount: dto.priceAmount,
      currency: dto.currency,
      currentPeriodStart: dto.currentPeriodStart,
      currentPeriodEnd: dto.currentPeriodEnd,
      gracePeriodEnd: dto.gracePeriodEnd,
      createdAt: dto.createdAt,
      cancelAtPeriodEnd: dto.cancelAtPeriodEnd,
      customerEmail: dto.user?.emailAddress,
      plan: dto.plan?.name ?? 'Plan #${dto.planId}',
      id: '#SUB-${dto.id}',
      customer: customerName,
      cadence: cadenceLabel,
      price: formattedPrice,
      cycle: cycleStr,
      status: normalizedStatus,
      renew: renewLabel,
      renewColor: renewCol,
      action: _actionLabelMap[normalizedStatus] ?? 'Manage',
    );
  }

  /// Formatted period start date string (e.g. `10.10.2026`).
  String get periodStartFormatted =>
      currentPeriodStart != null
          ? SubscriptionsController.formatDate(currentPeriodStart)
          : SubscriptionsController.heroPeriodStart;

  /// Formatted period end date string (e.g. `10.11.2026`).
  String get periodEndFormatted =>
      currentPeriodEnd != null
          ? SubscriptionsController.formatDate(currentPeriodEnd)
          : SubscriptionsController.heroPeriodNext;

  /// Clean base price without cadence suffix (e.g. `₹4,999`).
  String get cleanPrice =>
      price.contains('/') ? price.split('/').first.trim() : price;

  /// Clean cadence unit string (e.g. ` / month` or ` / year`).
  String get intervalUnit =>
      cadence.toLowerCase() == 'annual' ? ' / year' : ' / month';
}

class _RefundablePaymentTarget {
  const _RefundablePaymentTarget({
    required this.details,
    required this.paymentDbId,
  });

  final RefundPaymentDetails details;
  final int paymentDbId;
}

/// Model representing a status filter pill tab with count.
class SubscriptionTabItem {
  final String label;
  final int count;

  const SubscriptionTabItem({required this.label, required this.count});
}

/// Controller managing business logic, live API fetching, reactive filtering,
/// search, and lifecycle operations for [SubscriptionsScreen].
class SubscriptionsController extends GetxController {
  SubscriptionsController({
    SubscriptionService? subscriptionService,
    RazorpayCheckoutService? razorpayService,
  }) : _subscriptionService = subscriptionService ?? SubscriptionService(),
       _razorpayService = razorpayService ?? RazorpayCheckoutService();

  final Logger logger = Logger();
  final SubscriptionService _subscriptionService;
  final RazorpayCheckoutService _razorpayService;

  // ---------------------------------------------------------------------------
  // Reactive Observables
  // ---------------------------------------------------------------------------
  final RxString selectedFilter = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isProcessingAction = false.obs;
  final RxBool hasLoadedFromApi = false.obs;
  final RxnString errorMessage = RxnString(null);

  final RxInt currentPage = 1.obs;
  final RxInt rowsPerPage = 5.obs;
  static const List<int> rowsPerPageOptions = [5, 10, 20];

  final Rx<SubscriptionItem?> selectedSubscription = Rx<SubscriptionItem?>(
    null,
  );
  final RxBool isCreatingSubscription = false.obs;
  late final RxList<SubscriptionItem> subscriptionsList;

  // ---------------------------------------------------------------------------
  // Static Fallbacks & Constants (Used in widget tests & initial render)
  // ---------------------------------------------------------------------------
  static const String heroPlanName = 'Enterprise Plan';
  static const String heroPlanStatus = 'Active';
  static const String heroSubscriptionId = '#SUB-1042';
  static const String heroCadenceNotice =
      '#SUB-1042 · Billed monthly · Auto-renew on';
  static const String heroPriceFormatted = '₹4,999';
  static const String heroPriceInterval = ' / month';
  static const String heroPeriodStats = '15 days elapsed · 16 days remaining';
  static const double heroProgressFactor = 0.48;
  static const String heroPeriodStart = '10.10.2026';
  static const String heroPeriodNext = '10.11.2026';

  static const String dunningTitle =
      'Payment failed. Orbit Health is in its grace period (3 days remaining)';
  static const String dunningDescription =
      'We were unable to renew this subscription. Please update the payment method to avoid service interruption.';

  static const String downgradeTitle = 'Downgrade scheduled';
  static const String downgradeDescription =
      'Your plan will automatically change to Growth on 10.11.2026.';

  static const List<String> statusFilterTabs = [
    'All',
    'Active',
    'Trialing',
    'Past Due',
    'Paused',
    'Pending Payment',
    'Cancelled',
    'Expired',
  ];

  static const List<SubscriptionItem> defaultSubscriptions = [
    SubscriptionItem(
      plan: 'Enterprise',
      id: '#SUB-1042',
      customer: 'Northwind Labs',
      cadence: 'Monthly',
      price: '₹4,999 / mo',
      cycle: '10.10.2026 → 10.11.2026',
      status: 'Active',
      renew: '✓ On',
      renewColor: AppColors.successText,
      action: 'Manage',
    ),
    SubscriptionItem(
      plan: 'Growth',
      id: '#SUB-1041',
      customer: 'Acme Studio',
      cadence: 'Annual',
      price: '₹14,990 / yr',
      cycle: '24.11.2025 → 24.11.2026',
      status: 'Active',
      renew: '✓ On',
      renewColor: AppColors.successText,
      action: 'Manage',
    ),
    SubscriptionItem(
      plan: 'Starter',
      id: '#SUB-1040',
      customer: 'Brightloop Co.',
      cadence: 'Monthly',
      price: '₹499 / mo',
      cycle: '22.10.2026 → 05.11.2026',
      status: 'Trialing',
      renew: '✓ On',
      renewColor: AppColors.successText,
      action: 'Upgrade to Paid',
    ),
    SubscriptionItem(
      plan: 'Growth',
      id: '#SUB-1039',
      customer: 'Orbit Health',
      cadence: 'Monthly',
      price: '₹1,499 / mo',
      cycle: '19.09.2026 → 19.10.2026',
      status: 'Past Due',
      renew: '✓ On',
      renewColor: AppColors.successText,
      action: 'Pay Now',
    ),
    SubscriptionItem(
      plan: 'Starter',
      id: '#SUB-1038',
      customer: 'Pinecrest Retail',
      cadence: 'Monthly',
      price: '₹499 / mo',
      cycle: 'Not started',
      status: 'Pending Payment',
      renew: '—',
      renewColor: AppColors.textSecondaryLight,
      action: 'Complete Payment',
    ),
    SubscriptionItem(
      plan: 'Enterprise',
      id: '#SUB-1037',
      customer: 'Lumen Media',
      cadence: 'Annual',
      price: '₹49,990 / yr',
      cycle: '12.11.2025 → 12.11.2026',
      status: 'Cancelled',
      renew: 'Cancels on 12.11.2026',
      renewColor: AppColors.textSecondaryLight,
      action: 'Reactivate',
    ),
    SubscriptionItem(
      plan: 'Growth',
      id: '#SUB-1036',
      customer: 'Vantage Cloud',
      cadence: 'Monthly',
      price: '₹1,499 / mo',
      cycle: '30.07.2026 → 30.08.2026',
      status: 'Expired',
      renew: '—',
      renewColor: AppColors.textSecondaryLight,
      action: 'Re-subscribe',
    ),
    SubscriptionItem(
      plan: 'Starter',
      id: '#SUB-1035',
      customer: 'Kestrel Analytics',
      cadence: 'Monthly',
      price: '₹499 / mo',
      cycle: '07.10.2026 → 07.11.2026',
      status: 'Active',
      renew: '✓ On',
      renewColor: AppColors.successText,
      action: 'Manage',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Lifecycle Hooks
  // ---------------------------------------------------------------------------
  @override
  void onInit() {
    super.onInit();
    subscriptionsList = RxList<SubscriptionItem>(
      List.from(defaultSubscriptions),
    );
    searchController.addListener(() {
      searchQuery.value = searchController.text;
      currentPage.value = 1;
    });
    logger.i('SubscriptionsController initialized');

    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (!isTest) {
      fetchSubscriptions();
    }
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // API Integration: Fetch & Refresh Subscriptions
  // ---------------------------------------------------------------------------
  Future<void> fetchSubscriptions({bool silent = false}) async {
    if (PrototypeMode.guardFetch(
      silent: silent,
      setLoading: (v) => isLoading.value = v,
    )) {
      return;
    }
    try {
      if (!silent) {
        isLoading.value = true;
      }
      errorMessage.value = null;

      final listAll = Get.isRegistered<GlobalController>() &&
          GlobalController.to.can(AppFeature.subscriptionsListAllUsers);

      final response = await _subscriptionService.getMySubscriptions(
        allUsers: listAll,
      );

      if (response.success && response.data != null) {
        final mapped = response.data!.map(SubscriptionItem.fromDto).toList();
        subscriptionsList.assignAll(mapped);
        hasLoadedFromApi.value = true;

        // Keep selectedSubscription synced if currently inspecting details
        final activeSelected = selectedSubscription.value;
        if (activeSelected?.subscriptionId != null) {
          selectedSubscription.value = mapped.firstWhereOrNull(
            (s) => s.subscriptionId == activeSelected!.subscriptionId,
          );
        }
      } else {
        errorMessage.value =
            response.message ?? 'Unable to load subscriptions.';
      }
    } catch (e, stack) {
      logger.e('Failed to load subscriptions: $e', error: e, stackTrace: stack);
      errorMessage.value = 'Unable to load subscriptions: $e';
    } finally {
      isLoading.value = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Dynamic Banner & Hero Getters
  // ---------------------------------------------------------------------------
  SubscriptionItem? get pastDueSubscription {
    if (!hasLoadedFromApi.value) {
      return defaultSubscriptions.firstWhereOrNull(
        (s) => s.status == 'Past Due',
      );
    }
    return subscriptionsList.firstWhereOrNull((s) => s.status == 'Past Due');
  }

  String get activeDunningTitle {
    final sub = pastDueSubscription;
    if (sub == null || !hasLoadedFromApi.value) return dunningTitle;
    final daysLeft = sub.gracePeriodEnd != null
        ? sub.gracePeriodEnd!
              .toUtc()
              .difference(DateTime.now().toUtc())
              .inDays
              .clamp(0, 30)
        : 3;
    return 'Payment failed. ${sub.customer} is in its grace period ($daysLeft day${daysLeft == 1 ? '' : 's'} remaining)';
  }

  String get activeDunningDescription {
    final sub = pastDueSubscription;
    if (sub == null || !hasLoadedFromApi.value) return dunningDescription;
    return 'We were unable to renew ${sub.plan} (${sub.id}). Please update the payment method or settle the overdue invoice to avoid service interruption.';
  }

  SubscriptionItem? get scheduledDowngradeSubscription {
    if (!hasLoadedFromApi.value) {
      return defaultSubscriptions.first;
    }
    return subscriptionsList.firstWhereOrNull((s) => s.pendingPlanId != null);
  }

  String get activeDowngradeDescription {
    final sub = scheduledDowngradeSubscription;
    if (sub == null || !hasLoadedFromApi.value) return downgradeDescription;
    final targetPlan = sub.pendingPlanName ?? 'the scheduled plan';
    return '${sub.plan} (${sub.id}) will automatically change to $targetPlan on ${sub.periodEndFormatted}.';
  }

  SubscriptionItem? get heroSubscription {
    if (!hasLoadedFromApi.value) {
      return defaultSubscriptions.first;
    }
    return subscriptionsList.firstWhereOrNull((s) => s.status == 'Active') ??
        subscriptionsList.firstWhereOrNull((s) => s.status == 'Trialing') ??
        subscriptionsList.firstWhereOrNull((s) => s.status == 'Past Due') ??
        subscriptionsList.firstWhereOrNull((s) => s.status == 'Paused') ??
        subscriptionsList.firstOrNull;
  }

  String get activeHeroPlanName {
    final hero = heroSubscription;
    if (hero == null || !hasLoadedFromApi.value) return heroPlanName;
    return hero.plan.toLowerCase().contains('plan')
        ? hero.plan
        : '${hero.plan} Plan';
  }

  String get activeHeroPlanStatus =>
      hasLoadedFromApi.value ? (heroSubscription?.status ?? 'Active') : heroPlanStatus;

  String get activeHeroCadenceNotice {
    final hero = heroSubscription;
    if (hero == null || !hasLoadedFromApi.value) return heroCadenceNotice;
    final renewStatus = hero.cancelAtPeriodEnd
        ? 'Auto-renew off'
        : (hero.status == 'Paused' ? 'Paused' : 'Auto-renew on');
    return '${hero.id} · Billed ${hero.cadence.toLowerCase()} · $renewStatus';
  }

  String get activeHeroPrice =>
      hasLoadedFromApi.value
          ? (heroSubscription?.cleanPrice ?? heroPriceFormatted)
          : heroPriceFormatted;

  String get activeHeroPriceInterval =>
      hasLoadedFromApi.value
          ? (heroSubscription?.intervalUnit ?? heroPriceInterval)
          : heroPriceInterval;

  double get activeHeroProgressFactor {
    final hero = heroSubscription;
    if (hero == null ||
        !hasLoadedFromApi.value ||
        hero.currentPeriodStart == null ||
        hero.currentPeriodEnd == null) {
      return heroProgressFactor;
    }
    final total = hero.currentPeriodEnd!
        .difference(hero.currentPeriodStart!)
        .inHours
        .clamp(1, 87840);
    final elapsed = DateTime.now()
        .toUtc()
        .difference(hero.currentPeriodStart!.toUtc())
        .inHours
        .clamp(0, total);
    return (elapsed / total).clamp(0.0, 1.0);
  }

  String get activeHeroPeriodStats {
    final hero = heroSubscription;
    if (hero == null ||
        !hasLoadedFromApi.value ||
        hero.currentPeriodStart == null ||
        hero.currentPeriodEnd == null) {
      return heroPeriodStats;
    }
    final totalDays = hero.currentPeriodEnd!
        .difference(hero.currentPeriodStart!)
        .inDays
        .clamp(1, 3660);
    final elapsedDays = DateTime.now()
        .toUtc()
        .difference(hero.currentPeriodStart!.toUtc())
        .inDays
        .clamp(0, totalDays);
    final remainingDays = (totalDays - elapsedDays).clamp(0, totalDays);
    return '$elapsedDays days elapsed · $remainingDays days remaining';
  }

  String get activeHeroPeriodStart =>
      hasLoadedFromApi.value
          ? (heroSubscription?.periodStartFormatted ?? heroPeriodStart)
          : heroPeriodStart;

  String get activeHeroPeriodNext =>
      hasLoadedFromApi.value
          ? (heroSubscription?.periodEndFormatted ?? heroPeriodNext)
          : heroPeriodNext;

  // ---------------------------------------------------------------------------
  // Filtering & Pagination
  // ---------------------------------------------------------------------------
  void setFilter(String filter) {
    selectedFilter.value = filter;
    currentPage.value = 1;
  }

  int getTabCount(String tabLabel) {
    if (tabLabel == 'All') return subscriptionsList.length;
    return subscriptionsList.where((item) => item.status == tabLabel).length;
  }

  List<SubscriptionItem> get filteredSubscriptions {
    final filter = selectedFilter.value;
    final query = searchQuery.value.trim().toLowerCase();

    return subscriptionsList.where((sub) {
      final matchesFilter = (filter == 'All' || sub.status == filter);
      final matchesQuery =
          query.isEmpty ||
          sub.plan.toLowerCase().contains(query) ||
          sub.id.toLowerCase().contains(query) ||
          sub.customer.toLowerCase().contains(query) ||
          (sub.customerEmail?.toLowerCase().contains(query) ?? false);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  int get totalPages {
    final count = filteredSubscriptions.length;
    if (count == 0) return 1;
    return (count / rowsPerPage.value).ceil();
  }

  List<SubscriptionItem> get paginatedSubscriptions {
    final list = filteredSubscriptions;
    final total = list.length;
    if (total == 0) return [];
    final start = (currentPage.value - 1) * rowsPerPage.value;
    if (start >= total) {
      currentPage.value = 1;
      return list.take(rowsPerPage.value).toList();
    }
    return list.skip(start).take(rowsPerPage.value).toList();
  }

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  void setPage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage.value = page;
    }
  }

  void setRowsPerPage(int count) {
    rowsPerPage.value = count;
    currentPage.value = 1;
  }

  // ---------------------------------------------------------------------------
  // Shared Helpers
  // ---------------------------------------------------------------------------
  static String formatDate(DateTime? dt) {
    if (dt == null) return '—';
    final d = dt.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day.$month.${d.year}';
  }

  static String formatRupees(num amount) {
    final str = amount.round().toString();
    if (str.length <= 3) return '₹$str';
    final lastThree = str.substring(str.length - 3);
    final remaining = str.substring(0, str.length - 3);
    final formattedRemaining = remaining.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{2})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '₹$formattedRemaining,$lastThree';
  }

  void _showSnackbar({
    required String title,
    required String message,
    bool isSuccess = false,
    bool isError = false,
  }) {
    if (isError) {
      CustomSnackbar.showFailure(title: title, message: message);
    } else if (isSuccess) {
      CustomSnackbar.showSuccess(title: title, message: message);
    } else {
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }

  /// Shared executor for lifecycle POST mutations (`cancel`, `pause`, `resume`, `cancelDowngrade`, `reactivate`).
  Future<void> _runLifecycleMutation({
    required SubscriptionItem? target,
    required Future<ApiResponse<SubscriptionDto>> Function(int id) apiCall,
    required String fallbackTitle,
    required String fallbackMessage,
    required String successTitle,
  }) async {
    final subId = target?.subscriptionId;
    if (subId == null) {
      _showSnackbar(title: fallbackTitle, message: fallbackMessage);
      return;
    }

    if (PrototypeMode.guardMutation(
      _subscriptionService,
      title: successTitle,
      message: fallbackMessage,
    )) {
      return;
    }

    isProcessingAction.value = true;
    final response = await apiCall(subId);
    isProcessingAction.value = false;

    if (response.success) {
      _showSnackbar(
        title: successTitle,
        message: response.message ?? fallbackMessage,
        isSuccess: true,
      );
      await fetchSubscriptions(silent: true);
    }
  }

  // ---------------------------------------------------------------------------
  // Action Handlers
  // ---------------------------------------------------------------------------
  Future<void> onPayNow([SubscriptionItem? target]) async {
    final item = target ?? pastDueSubscription;
    final subId = item?.subscriptionId;
    logger.i('Pay Now triggered for ${item?.id ?? "dunning"}');

    if (subId == null) {
      _showSnackbar(
        title: 'Checkout Triggered',
        message: 'Opening Razorpay payment portal for pending invoice...',
      );
      return;
    }

    if (PrototypeMode.enabled) {
      _showSnackbar(
        title: 'Payment Successful',
        message:
            'Payment simulated for ${item?.customer ?? 'subscription'} (prototype).',
        isSuccess: true,
      );
      return;
    }

    isProcessingAction.value = true;
    final response = await _subscriptionService.initiateCheckout(subId);

    if (!response.success || response.data == null) {
      isProcessingAction.value = false;
      return;
    }

    final payResult = await _razorpayService.openAndVerifyCheckout(
      checkoutData: response.data!,
      subscriptionService: _subscriptionService,
      description: '${item?.plan ?? "Subsyra"} Subscription Payment',
    );
    isProcessingAction.value = false;

    if (payResult.isVerified) {
      _showSnackbar(
        title: 'Payment Successful',
        message:
            'Payment verified and subscription activated for ${item?.customer ?? 'subscription'}.',
        isSuccess: true,
      );
      if (Get.isRegistered<PlanPricingController>()) {
        await Get.find<PlanPricingController>().refreshPlanDependentData();
      } else {
        await fetchSubscriptions(silent: true);
        if (Get.isRegistered<DashboardController>()) {
          await Get.find<DashboardController>().fetchDashboardData(silent: true);
        }
        if (Get.isRegistered<InvoicesController>()) {
          await Get.find<InvoicesController>().fetchInvoicesData(silent: true);
        }
      }
    } else if (payResult.isCancelled) {
      CustomSnackbar.showInfo(
        title: 'Payment Cancelled',
        message: 'Razorpay checkout was closed before payment completed.',
      );
    } else {
      CustomSnackbar.showFailure(
        title: 'Payment Failed',
        message: payResult.errorMessage ?? 'Unable to verify payment.',
      );
    }
  }

  Future<void> onKeepCurrentPlan([SubscriptionItem? target]) async {
    final item = target ?? scheduledDowngradeSubscription;
    logger.i('Keep Current Plan clicked for ${item?.id}');

    await _runLifecycleMutation(
      target: item,
      apiCall: _subscriptionService.cancelDowngrade,
      fallbackTitle: 'Downgrade Retained',
      fallbackMessage:
          'Scheduled downgrade cancelled. You will continue on ${item?.plan ?? "your current"} Plan.',
      successTitle: 'Downgrade Cancelled',
    );
  }

  void onChangePlan() {
    logger.i('Change Plan triggered');
    if (Get.isRegistered<LandingController>()) {
      Get.find<LandingController>().onNavigate(Routes.plans);
    } else {
      _showSnackbar(
        title: 'Change Plan',
        message: 'Opening plan change and proration preview sheet...',
      );
    }
  }

  void onViewInvoices([SubscriptionItem? target]) {
    logger.i('View Invoices clicked${target != null ? " for ${target.id}" : ""}');
    if (Get.isRegistered<LandingController>()) {
      Get.find<LandingController>().navigateToInvoices(
        subscriptionId: target?.subscriptionId,
      );
    } else {
      _showSnackbar(
        title: 'Invoices',
        message: target != null
            ? 'Fetching billing receipts and invoices for ${target.customer}...'
            : 'Loading invoice history and payment receipts...',
      );
    }
  }

  Future<void> onCancelSubscription([SubscriptionItem? target]) async {
    final item = target ?? heroSubscription;
    logger.i('Cancel Subscription initiated for ${item?.id}');

    await _runLifecycleMutation(
      target: item,
      apiCall: _subscriptionService.cancelSubscription,
      fallbackTitle: 'Cancel Subscription',
      fallbackMessage:
          'Access will remain active until ${item?.periodEndFormatted ?? heroPeriodNext}.',
      successTitle: 'Cancellation Scheduled',
    );
  }

  void onRowAction(SubscriptionItem item) {
    logger.i('Row action "${item.action}" clicked for ${item.id}');
    switch (item.status) {
      case 'Active':
        onViewDetails(item);
        break;
      case 'Trialing':
        onChangePlan();
        break;
      case 'Past Due':
      case 'Pending Payment':
        onPayNow(item);
        break;
      case 'Paused':
        onTogglePauseSubscription(item);
        break;
      case 'Cancelled':
        onReactivateSubscription(item);
        break;
      case 'Expired':
        onNewSubscription();
        break;
      default:
        onViewDetails(item);
    }
  }

  void onNewSubscription() {
    logger.i('New Subscription clicked - opening add subscription flow');
    selectedSubscription.value = null;
    isCreatingSubscription.value = true;
    if (Get.isRegistered<AddSubscriptionController>()) {
      Get.find<AddSubscriptionController>().reset();
    }
  }

  void cancelCreateSubscription() {
    logger.i('Add subscription cancelled');
    isCreatingSubscription.value = false;
  }

  void addSubscription(SubscriptionItem item) {
    logger.i('Adding new subscription: ${item.id} for ${item.customer}');
    subscriptionsList.insert(0, item);
    isCreatingSubscription.value = false;
    selectedSubscription.value = item;
    _showSnackbar(
      title: 'Subscription Activated',
      message:
          'Successfully created ${item.plan} Plan for ${item.customer} (${item.id}).',
      isSuccess: true,
    );
    if (hasLoadedFromApi.value) {
      fetchSubscriptions(silent: true);
    }
  }

  Future<void> finalizeNewSubscription(
    SubscriptionItem item, {
    bool clearSelection = false,
  }) async {
    isCreatingSubscription.value = false;
    selectedSubscription.value = clearSelection ? null : item;
    _showSnackbar(
      title: 'Subscription Created',
      message:
          'Successfully created ${item.plan} for ${item.customer} (${item.id}).',
      isSuccess: true,
    );
    await fetchSubscriptions(silent: true);
    if (!clearSelection && item.subscriptionId != null) {
      selectedSubscription.value = subscriptionsList.firstWhereOrNull(
            (s) => s.subscriptionId == item.subscriptionId,
          ) ??
          item;
    }
  }

  void onViewDetails(SubscriptionItem item) {
    logger.i('View Details clicked for ${item.id}');
    selectedSubscription.value = item;
  }

  void clearSelectedSubscription() {
    selectedSubscription.value = null;
  }

  void onViewInvoicesForItem(SubscriptionItem item) => onViewInvoices(item);

  void onUpdatePaymentMethod(SubscriptionItem item) {
    logger.i('Update Payment Method clicked for ${item.id}');
    onPayNow(item);
  }

  Future<void> onTogglePauseSubscription(SubscriptionItem item) async {
    final isPaused = item.status == 'Paused';
    logger.i('${isPaused ? "Resume" : "Pause"} clicked for ${item.id}');

    await _runLifecycleMutation(
      target: item,
      apiCall: isPaused
          ? _subscriptionService.resumeSubscription
          : _subscriptionService.pauseSubscription,
      fallbackTitle: isPaused ? 'Subscription Resumed' : 'Pause Subscription',
      fallbackMessage: isPaused
          ? 'Recurring billing resumed for ${item.customer} (${item.id}).'
          : 'Subscription paused. Next billing cycle suspended for ${item.customer} (${item.id}).',
      successTitle: isPaused ? 'Subscription Resumed' : 'Subscription Paused',
    );
  }

  Future<void> onReactivateSubscription(SubscriptionItem item) async {
    logger.i('Reactivate clicked for ${item.id}');
    await _runLifecycleMutation(
      target: item,
      apiCall: _subscriptionService.reactivateSubscription,
      fallbackTitle: 'Subscription Reactivated',
      fallbackMessage:
          'Auto-renewal restored for ${item.customer} (${item.id}).',
      successTitle: 'Subscription Reactivated',
    );
  }

  Future<void> onCancelSubscriptionForItem(SubscriptionItem item) =>
      onCancelSubscription(item);

  bool get _isAdminRefundEligible =>
      Get.isRegistered<GlobalController>() &&
      GlobalController.to.can(AppFeature.subscriptionsIssueRefund);

  bool _isRefundablePaymentStatus(String? status) {
    final normalized = status?.toUpperCase() ?? '';
    return normalized == 'SUCCESS' || normalized == 'PARTIALLY_REFUNDED';
  }

  /// Resolves the latest refundable payment for a subscription and loads refund totals.
  Future<_RefundablePaymentTarget?> resolveRefundablePayment(
    SubscriptionItem item,
  ) async {
    final subId = item.subscriptionId;
    if (subId == null) return null;

    final paymentsResp = await _subscriptionService.getSubscriptionPayments(
      subscriptionId: subId,
    );

    if (!paymentsResp.success || paymentsResp.data == null) {
      return null;
    }

    final eligible = paymentsResp.data!.where((payment) {
      return _isRefundablePaymentStatus(payment['status'] as String?);
    }).toList();

    if (eligible.isEmpty) return null;

    eligible.sort((a, b) {
      final aId = (a['id'] as num?)?.toInt() ?? 0;
      final bId = (b['id'] as num?)?.toInt() ?? 0;
      return bId.compareTo(aId);
    });

    final latest = eligible.first;
    final paymentDbId = (latest['id'] as num?)?.toInt();
    if (paymentDbId == null) return null;

    double refundedPaise = 0;
    final refundsResp = await _subscriptionService.getPaymentRefunds(paymentDbId);
    if (refundsResp.success && refundsResp.data != null) {
      for (final entry in refundsResp.data!) {
        final refundStatus = (entry['status'] as String?)?.toUpperCase() ?? '';
        if (refundStatus == 'FAILED') continue;
        refundedPaise += (entry['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    final amountPaise = (latest['amount'] as num?)?.toDouble() ?? 0;
    final providerPaymentId = latest['provider_payment_id'] as String?;
    final provider = (latest['provider'] as String?)?.trim();

    final details = RefundPaymentDetails(
      paymentId: providerPaymentId?.isNotEmpty == true
          ? providerPaymentId!
          : 'PAY-$paymentDbId',
      method: provider?.isNotEmpty == true ? provider! : 'Razorpay',
      amount: amountPaise / 100.0,
      refundedAmount: refundedPaise / 100.0,
      orderId: latest['provider_order_id'] as String?,
    );

    if (!details.canRefund) return null;

    return _RefundablePaymentTarget(
      details: details,
      paymentDbId: paymentDbId,
    );
  }

  /// Loads live payment/refund data from the API, opens the refund modal, and posts the refund.
  Future<void> openIssueRefundFlow(
    BuildContext context,
    SubscriptionItem item,
  ) async {
    if (!_isAdminRefundEligible) {
      _showSnackbar(
        title: 'Admin Only',
        message: 'Only platform administrators can issue refunds.',
        isError: true,
      );
      return;
    }

    isProcessingAction.value = true;
    final target = await resolveRefundablePayment(item);
    isProcessingAction.value = false;

    if (target == null) {
      _showSnackbar(
        title: 'No Refundable Payment',
        message:
            'No successful payment with a remaining refundable balance was found for ${item.id}.',
        isError: true,
      );
      return;
    }

    if (!context.mounted) return;

    final result = await IssueRefundModalWidget.show(
      context: context,
      payment: target.details,
    );

    if (result == null) return;

    await onIssueRefundForItem(
      item,
      paymentId: target.paymentDbId,
      amount: result.amount,
      isFull: result.isFull,
      reason: result.reason,
    );
  }

  Future<void> onIssueRefundForItem(
    SubscriptionItem item, {
    required int paymentId,
    required double amount,
    required bool isFull,
    required String reason,
  }) async {
    logger.i(
      'Refund requested for ${item.id} on payment #$paymentId: ₹$amount (isFull: $isFull, reason: "$reason")',
    );

    if (!_isAdminRefundEligible) {
      _showSnackbar(
        title: 'Admin Only',
        message: 'Only platform administrators can issue refunds.',
        isError: true,
      );
      return;
    }

    if (PrototypeMode.enabled) {
      _showSnackbar(
        title: 'Refund Issued',
        message:
            '${isFull ? "Full" : "Partial"} refund of ₹${amount.toStringAsFixed(2)} simulated for ${item.customer} (${item.id}).',
        isSuccess: true,
      );
      return;
    }

    final subId = item.subscriptionId;
    if (subId == null) {
      if (!hasLoadedFromApi.value) {
        _showSnackbar(
          title: 'Refund Issued',
          message:
              '${isFull ? "Full" : "Partial"} refund of ₹${amount.toStringAsFixed(2)} issued for ${item.customer} (${item.id}).',
          isSuccess: true,
        );
      } else {
        _showSnackbar(
          title: 'Refund Failed',
          message: 'No payment record is linked to ${item.id}.',
          isError: true,
        );
      }
      return;
    }

    isProcessingAction.value = true;
    final refundResp = await _subscriptionService.issueRefund(
      paymentId: paymentId,
      amountPaise: (amount * 100).round(),
      reason: reason.trim().isEmpty ? 'Admin initiated refund' : reason.trim(),
    );
    isProcessingAction.value = false;

    if (refundResp.success) {
      final apiMessage = refundResp.message?.trim();
      _showSnackbar(
        title: 'Refund Issued',
        message: apiMessage?.isNotEmpty == true
            ? apiMessage!
            : '${isFull ? "Full" : "Partial"} refund of ₹${amount.toStringAsFixed(2)} processed for ${item.customer} (${item.id}).',
        isSuccess: true,
      );
      await fetchSubscriptions(silent: true);
      if (selectedSubscription.value?.subscriptionId == subId &&
          Get.isRegistered<SubscriptionDetailsController>()) {
        await Get.find<SubscriptionDetailsController>().fetchDetails(
          subId,
          silent: true,
        );
      }
    } else {
      _showSnackbar(
        title: 'Refund Failed',
        message:
            refundResp.message ??
            'Unable to process refund for payment #$paymentId.',
        isError: true,
      );
    }
  }
}
