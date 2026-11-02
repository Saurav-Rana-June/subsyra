import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/add_subscription.controller.dart';

/// Model representing a single subscription row in the Subscriptions table.
class SubscriptionItem {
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
}

/// Model representing a status filter pill tab with count.
class SubscriptionTabItem {
  final String label;
  final int count;

  const SubscriptionTabItem({required this.label, required this.count});
}

/// Controller managing business logic, reactive filtering, search,
/// and lifecycle operations for [SubscriptionsScreen].
class SubscriptionsController extends GetxController {
  final Logger logger = Logger();

  final RxString selectedFilter = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();

  /// Primary subscription data for the Hero Card
  static const String heroPlanName = 'Enterprise Plan';
  static const String heroPlanStatus = 'Active';
  static const String heroSubscriptionId = '#SUB-1042';
  static const String heroCadenceNotice =
      '#SUB-1042 · Billed monthly · Auto-renew on';
  static const String heroPriceFormatted = '₹4,999';
  static const String heroPriceInterval = ' / month';
  static const String heroPeriodStats = '15 days elapsed · 16 days remaining';
  static const double heroProgressFactor = 0.48; // 48% elapsed
  static const String heroPeriodStart = '10.10.2026';
  static const String heroPeriodNext = '10.11.2026';

  /// Dunning banner content
  static const String dunningTitle =
      'Payment failed. Orbit Health is in its grace period (3 days remaining)';
  static const String dunningDescription =
      'We were unable to renew this subscription. Please update the payment method to avoid service interruption.';

  /// Scheduled downgrade banner content
  static const String downgradeTitle = 'Downgrade scheduled';
  static const String downgradeDescription =
      'Your plan will automatically change to Growth on 10.11.2026.';

  /// Master Subscriptions dataset matching the specification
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

  static const List<String> statusFilterTabs = [
    'All',
    'Active',
    'Trialing',
    'Past Due',
    'Pending Payment',
    'Cancelled',
    'Expired',
  ];

  final RxInt currentPage = 1.obs;
  final RxInt rowsPerPage = 5.obs;
  static const List<int> rowsPerPageOptions = [5, 10, 20];

  /// Currently selected subscription for inspection in [SubscriptionDetailsView].
  final Rx<SubscriptionItem?> selectedSubscription = Rx<SubscriptionItem?>(
    null,
  );

  /// Whether the user is currently in the Add / Create New Subscription flow.
  final RxBool isCreatingSubscription = false.obs;

  /// Observable master list of subscriptions allowing runtime creation and mutation.
  late final RxList<SubscriptionItem> subscriptionsList;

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
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  /// Sets the active lifecycle status filter tab.
  void setFilter(String filter) {
    selectedFilter.value = filter;
    currentPage.value = 1;
  }

  /// Computes the number of items for a given filter tab label.
  int getTabCount(String tabLabel) {
    if (tabLabel == 'All') return subscriptionsList.length;
    return subscriptionsList.where((item) => item.status == tabLabel).length;
  }

  /// Filtered list of subscriptions based on active tab and search query.
  List<SubscriptionItem> get filteredSubscriptions {
    final filter = selectedFilter.value;
    final query = searchQuery.value.trim().toLowerCase();

    return subscriptionsList.where((sub) {
      final matchesFilter = (filter == 'All' || sub.status == filter);
      final matchesQuery =
          query.isEmpty ||
          sub.plan.toLowerCase().contains(query) ||
          sub.id.toLowerCase().contains(query) ||
          sub.customer.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  /// Total number of pages for current filtered result set.
  int get totalPages {
    final count = filteredSubscriptions.length;
    if (count == 0) return 1;
    return (count / rowsPerPage.value).ceil();
  }

  /// Paginated slice of the filtered subscriptions for the current page.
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

  /// Navigates to next page.
  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  /// Navigates to previous page.
  void previousPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  /// Sets specific page number.
  void setPage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage.value = page;
    }
  }

  /// Changes rows per page.
  void setRowsPerPage(int count) {
    rowsPerPage.value = count;
    currentPage.value = 1;
  }

  // ---------------------------------------------------------------------------
  // Action Handlers
  // ---------------------------------------------------------------------------
  void onPayNow() {
    logger.i('Pay Now clicked for dunning past due subscription');
    Get.snackbar(
      'Checkout Triggered',
      'Opening Razorpay payment portal for pending invoice...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onKeepCurrentPlan() {
    logger.i('Keep Current Plan clicked');
    Get.snackbar(
      'Downgrade Retained',
      'Scheduled downgrade cancelled. You will continue on Enterprise Plan.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onChangePlan() {
    logger.i('Change Plan modal opened');
    Get.snackbar(
      'Change Plan',
      'Opening plan change and proration preview sheet...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onViewInvoices() {
    logger.i('View Invoices clicked');
    Get.snackbar(
      'Invoices',
      'Loading invoice history and payment receipts...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onCancelSubscription() {
    logger.i('Cancel Subscription dialog initiated');
    Get.snackbar(
      'Cancel Subscription',
      'Access will remain active until 10.11.2026.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.danger,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onRowAction(SubscriptionItem item) {
    logger.i('Action "${item.action}" clicked for ${item.id}');
    Get.snackbar(
      item.action,
      'Processing ${item.action} for ${item.customer} (${item.plan})...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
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
    Get.snackbar(
      'Subscription Activated',
      'Successfully created ${item.plan} Plan for ${item.customer} (${item.id}).',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onViewDetails(SubscriptionItem item) {
    logger.i('View Details clicked for ${item.id}');
    selectedSubscription.value = item;
  }

  void clearSelectedSubscription() {
    selectedSubscription.value = null;
  }

  void onViewInvoicesForItem(SubscriptionItem item) {
    logger.i('View Invoices clicked for ${item.id}');
    Get.snackbar(
      'Invoices · ${item.id}',
      'Fetching billing receipts and invoices for ${item.customer}...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onUpdatePaymentMethod(SubscriptionItem item) {
    logger.i('Update Payment Method clicked for ${item.id}');
    Get.snackbar(
      'Payment Method',
      'Opening payment method update sheet for ${item.customer}...',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onTogglePauseSubscription(SubscriptionItem item) {
    logger.i('Toggle Pause clicked for ${item.id}');
    Get.snackbar(
      'Pause Subscription',
      'Subscription paused. Next billing cycle suspended for ${item.customer} (${item.id}).',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.warningText,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onCancelSubscriptionForItem(SubscriptionItem item) {
    logger.i('Cancel Subscription clicked for ${item.id}');
    Get.snackbar(
      'Cancel Subscription',
      'Initiating cancellation for ${item.customer} (${item.id}). Access remains until period ends.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.danger,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }

  void onIssueRefundForItem(
    SubscriptionItem item, {
    required double amount,
    required bool isFull,
    required String reason,
  }) {
    logger.i(
      'Refund processed for ${item.id}: ₹$amount (isFull: $isFull, reason: "$reason")',
    );
    Get.snackbar(
      'Refund Issued',
      '${isFull ? "Full" : "Partial"} refund of ₹${amount.toStringAsFixed(2)} issued for ${item.customer} (${item.id}).',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      borderRadius: AppRadius.input,
    );
  }
}
