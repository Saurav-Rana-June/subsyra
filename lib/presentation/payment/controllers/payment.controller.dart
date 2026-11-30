import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/razorpay_checkout_service.dart';
import 'package:subsyra/data/services/subscription_service.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Single refund entry associated with a payment transaction.
class PaymentRefundItem {
  const PaymentRefundItem({
    required this.id,
    required this.providerRefundId,
    required this.amount,
    required this.currency,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  final int id;
  final String providerRefundId;
  final double amount;
  final String currency;
  final String reason;
  final String status;
  final DateTime createdAt;

  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';

  String get dateFormatted => AppDateFormat.formatDateTime(createdAt);

  String get statusLabel {
    switch (status.toUpperCase()) {
      case 'PROCESSED':
        return 'Processed';
      case 'PENDING':
        return 'Pending';
      case 'FAILED':
      default:
        return 'Failed';
    }
  }

  Color get statusBackgroundColor {
    switch (status) {
      case 'PROCESSED':
        return AppColors.successContainer;
      case 'PENDING':
        return AppColors.warningContainer;
      case 'FAILED':
      default:
        return AppColors.dangerContainer;
    }
  }

  Color get statusForegroundColor {
    switch (status) {
      case 'PROCESSED':
        return AppColors.successText;
      case 'PENDING':
        return AppColors.warningText;
      case 'FAILED':
      default:
        return AppColors.dangerText;
    }
  }
}

/// Representation of a payment transaction record in the Subsyra payment gateway.
class PaymentItem {
  const PaymentItem({
    required this.id,
    required this.providerPaymentId,
    required this.providerOrderId,
    required this.subscriptionId,
    required this.customerName,
    required this.customerEmail,
    required this.amount,
    required this.currency,
    required this.method,
    required this.methodIcon,
    required this.status,
    required this.createdAt,
    this.failureReason,
    this.refundedAmount = 0.0,
    this.refunds = const [],
  });

  final String id;
  final String providerPaymentId;
  final String providerOrderId;
  final String subscriptionId;
  final String customerName;
  final String customerEmail;
  final double amount;
  final String currency;
  final String method;
  final IconData methodIcon;
  final String status;
  final DateTime createdAt;
  final String? failureReason;
  final double refundedAmount;
  final List<PaymentRefundItem> refunds;

  String get customerInitial =>
      customerName.isNotEmpty ? customerName[0].toUpperCase() : 'C';

  String get methodName {
    if (method.contains('·')) {
      return method.split('·').first.trim();
    }
    if (method.contains('-')) {
      return method.split('-').first.trim();
    }
    if (method.contains('(')) {
      return method.split('(').first.trim();
    }
    return method;
  }

  double get remainingRefundable =>
      (amount - refundedAmount).clamp(0.0, double.infinity);

  bool get canRefund =>
      (status == 'SUCCESS' || status == 'PARTIALLY_REFUNDED') &&
      remainingRefundable > 0.01;

  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';
  String get dateFormatted => AppDateFormat.formatDateTime(createdAt);
  String get refundedFormatted => '₹${refundedAmount.toStringAsFixed(2)}';
  String get remainingFormatted => '₹${remainingRefundable.toStringAsFixed(2)}';

  String get statusLabel {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
        return 'Success';
      case 'PENDING':
        return 'Pending';
      case 'FAILED':
        return 'Failed';
      case 'REFUNDED':
        return 'Refunded';
      case 'PARTIALLY_REFUNDED':
        return 'Partially Refunded';
      default:
        return status;
    }
  }

  Color get statusBackgroundColor {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
        return AppColors.successContainer;
      case 'PARTIALLY_REFUNDED':
      case 'REFUNDED':
        return AppColors.infoContainer;
      case 'PENDING':
        return AppColors.warningContainer;
      case 'FAILED':
      default:
        return AppColors.dangerContainer;
    }
  }

  Color get statusForegroundColor {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
        return AppColors.successText;
      case 'PARTIALLY_REFUNDED':
      case 'REFUNDED':
        return AppColors.infoText;
      case 'PENDING':
        return AppColors.warningText;
      case 'FAILED':
      default:
        return AppColors.dangerText;
    }
  }

  BorderSide? get statusBorder => null;

  PaymentItem copyWith({
    String? status,
    double? refundedAmount,
    List<PaymentRefundItem>? refunds,
  }) {
    return PaymentItem(
      id: id,
      providerPaymentId: providerPaymentId,
      providerOrderId: providerOrderId,
      subscriptionId: subscriptionId,
      customerName: customerName,
      customerEmail: customerEmail,
      amount: amount,
      currency: currency,
      method: method,
      methodIcon: methodIcon,
      status: status ?? this.status,
      createdAt: createdAt,
      failureReason: failureReason,
      refundedAmount: refundedAmount ?? this.refundedAmount,
      refunds: refunds ?? this.refunds,
    );
  }
}

/// Controller managing Payment gateway transactions, KPI calculations,
/// filtering, search, pagination, drawer details, and refund operations.
class PaymentController extends GetxController {
  PaymentController({
    SubscriptionService? subscriptionService,
    RazorpayCheckoutService? razorpayService,
  }) : _subscriptionService = subscriptionService ?? SubscriptionService(),
       _razorpayService = razorpayService ?? RazorpayCheckoutService();

  final _logger = Logger();
  final SubscriptionService _subscriptionService;
  final RazorpayCheckoutService _razorpayService;

  // ---------------------------------------------------------------------------
  // Reactive Filter & Search Observables
  // ---------------------------------------------------------------------------
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusFilter = 'All'.obs;
  final RxString selectedDateRange = 'Last 30 Days'.obs;

  List<CustomFilterTabItem<String>> get statusTabs {
    final all = payments;
    return [
      CustomFilterTabItem<String>(
        value: 'All',
        label: 'All',
        count: all.length,
      ),
      CustomFilterTabItem<String>(
        value: 'Success',
        label: 'Success',
        count: all.where((p) => p.status == 'SUCCESS').length,
      ),
      CustomFilterTabItem<String>(
        value: 'Pending',
        label: 'Pending',
        count: all.where((p) => p.status == 'PENDING').length,
      ),
      CustomFilterTabItem<String>(
        value: 'Failed',
        label: 'Failed',
        count: all.where((p) => p.status == 'FAILED').length,
      ),
      CustomFilterTabItem<String>(
        value: 'Refunded',
        label: 'Refunded',
        count: all
            .where(
              (p) => p.status == 'REFUNDED' || p.status == 'PARTIALLY_REFUNDED',
            )
            .length,
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Pagination State
  // ---------------------------------------------------------------------------
  final RxInt currentPage = 1.obs;
  final RxInt rowsPerPage = 10.obs;

  // ---------------------------------------------------------------------------
  // Modals & Drawer Overlays
  // ---------------------------------------------------------------------------
  final Rxn<PaymentItem> selectedPayment = Rxn<PaymentItem>();
  final Rxn<PaymentItem> refundingPayment = Rxn<PaymentItem>();

  // Feedback Banner
  final RxString noticeMessage = ''.obs;
  final RxString noticeTone = 'success'.obs;

  // ---------------------------------------------------------------------------
  // Dataset: Primary Seed Transactions
  // ---------------------------------------------------------------------------
  final RxList<PaymentItem> payments = <PaymentItem>[
    PaymentItem(
      id: 'PAY-8921',
      providerPaymentId: 'pay_P0918237192',
      providerOrderId: 'order_O99182371',
      subscriptionId: 'SUB-1042',
      customerName: 'Sarah Jenkins',
      customerEmail: 'sarah.j@acme.corp',
      amount: 4999.00,
      currency: 'INR',
      method: 'UPI · Google Pay',
      methodIcon: LucideIcons.smartphone,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(minutes: 24)),
    ),
    PaymentItem(
      id: 'PAY-8920',
      providerPaymentId: 'pay_P8829102911',
      providerOrderId: 'order_O88291029',
      subscriptionId: 'SUB-1039',
      customerName: 'Marcus Vance',
      customerEmail: 'm.vance@techflow.io',
      amount: 12499.00,
      currency: 'INR',
      method: 'Credit Card · Visa 4242',
      methodIcon: LucideIcons.creditCard,
      status: 'PARTIALLY_REFUNDED',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      refundedAmount: 2500.00,
      refunds: [
        PaymentRefundItem(
          id: 101,
          providerRefundId: 'rfnd_R119283719',
          amount: 2500.00,
          currency: 'INR',
          reason: 'Customer requested plan downgrade adjustment',
          status: 'PROCESSED',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
      ],
    ),
    PaymentItem(
      id: 'PAY-8919',
      providerPaymentId: 'pay_P7718293012',
      providerOrderId: 'order_O77182930',
      subscriptionId: 'SUB-1035',
      customerName: 'Aarav Sharma',
      customerEmail: 'aarav.sharma@infrasys.in',
      amount: 2499.00,
      currency: 'INR',
      method: 'Net Banking · HDFC',
      methodIcon: LucideIcons.building,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(hours: 7)),
    ),
    PaymentItem(
      id: 'PAY-8918',
      providerPaymentId: 'pay_P6619283011',
      providerOrderId: 'order_O66192830',
      subscriptionId: 'SUB-1031',
      customerName: 'Elena Rostova',
      customerEmail: 'elena@novasoft.dev',
      amount: 4999.00,
      currency: 'INR',
      method: 'Credit Card · Mastercard 8812',
      methodIcon: LucideIcons.creditCard,
      status: 'FAILED',
      createdAt: DateTime.now().subtract(const Duration(hours: 14)),
      failureReason: 'Gateway error: 3D Secure authentication timed out',
    ),
    PaymentItem(
      id: 'PAY-8917',
      providerPaymentId: 'pay_P5519283910',
      providerOrderId: 'order_O55192839',
      subscriptionId: 'SUB-1028',
      customerName: 'Liam Chen',
      customerEmail: 'liam@vertexlabs.co',
      amount: 7999.00,
      currency: 'INR',
      method: 'UPI · PhonePe',
      methodIcon: LucideIcons.smartphone,
      status: 'REFUNDED',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      refundedAmount: 7999.00,
      refunds: [
        PaymentRefundItem(
          id: 102,
          providerRefundId: 'rfnd_R229182390',
          amount: 7999.00,
          currency: 'INR',
          reason: 'Duplicate checkout transaction resolution',
          status: 'PROCESSED',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
    ),
    PaymentItem(
      id: 'PAY-8916',
      providerPaymentId: 'pay_P4418293019',
      providerOrderId: 'order_O44182930',
      subscriptionId: 'SUB-1024',
      customerName: 'Priya Patel',
      customerEmail: 'priya@cloudcraft.in',
      amount: 1499.00,
      currency: 'INR',
      method: 'Credit Card · Amex 1004',
      methodIcon: LucideIcons.creditCard,
      status: 'PENDING',
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
    ),
    PaymentItem(
      id: 'PAY-8915',
      providerPaymentId: 'pay_P3318293018',
      providerOrderId: 'order_O33182930',
      subscriptionId: 'SUB-1020',
      customerName: 'David Kim',
      customerEmail: 'david@synergyai.org',
      amount: 9999.00,
      currency: 'INR',
      method: 'Net Banking · ICICI',
      methodIcon: LucideIcons.building,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    PaymentItem(
      id: 'PAY-8914',
      providerPaymentId: 'pay_P2218293017',
      providerOrderId: 'order_O22182930',
      subscriptionId: 'SUB-1016',
      customerName: 'Chloe Bennett',
      customerEmail: 'chloe@apexdesign.studio',
      amount: 4999.00,
      currency: 'INR',
      method: 'UPI · Paytm',
      methodIcon: LucideIcons.smartphone,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    PaymentItem(
      id: 'PAY-8913',
      providerPaymentId: 'pay_P1118293016',
      providerOrderId: 'order_O11182930',
      subscriptionId: 'SUB-1012',
      customerName: 'Rohan Mehra',
      customerEmail: 'rohan.m@zenithmedia.com',
      amount: 3499.00,
      currency: 'INR',
      method: 'Credit Card · Visa 9021',
      methodIcon: LucideIcons.creditCard,
      status: 'FAILED',
      createdAt: DateTime.now().subtract(const Duration(days: 3, hours: 8)),
      failureReason: 'Insufficient funds in customer card account',
    ),
    PaymentItem(
      id: 'PAY-8912',
      providerPaymentId: 'pay_P0018293015',
      providerOrderId: 'order_O00182930',
      subscriptionId: 'SUB-1008',
      customerName: 'Ananya Roy',
      customerEmail: 'ananya@scaleup.io',
      amount: 12499.00,
      currency: 'INR',
      method: 'Net Banking · SBI',
      methodIcon: LucideIcons.building,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    PaymentItem(
      id: 'PAY-8911',
      providerPaymentId: 'pay_P9918293014',
      providerOrderId: 'order_O99182930',
      subscriptionId: 'SUB-1004',
      customerName: 'Michael Scott',
      customerEmail: 'michael@dunder.com',
      amount: 1999.00,
      currency: 'INR',
      method: 'UPI · Google Pay',
      methodIcon: LucideIcons.smartphone,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    PaymentItem(
      id: 'PAY-8910',
      providerPaymentId: 'pay_P8818293013',
      providerOrderId: 'order_O88182930',
      subscriptionId: 'SUB-1001',
      customerName: 'Grace Hopper',
      customerEmail: 'grace@compiler.org',
      amount: 8999.00,
      currency: 'INR',
      method: 'Credit Card · Visa 1234',
      methodIcon: LucideIcons.creditCard,
      status: 'SUCCESS',
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
    ),
  ].obs;

  // ---------------------------------------------------------------------------
  // KPI Metrics Calculation
  // ---------------------------------------------------------------------------
  double get totalVolume {
    return payments
        .where((p) => p.status == 'SUCCESS' || p.status == 'PARTIALLY_REFUNDED')
        .fold(0.0, (sum, p) => sum + p.amount);
  }

  String get totalVolumeFormatted => '₹${_formatCurrency0(totalVolume)}';

  int get successfulCount {
    return payments
        .where((p) => p.status == 'SUCCESS' || p.status == 'PARTIALLY_REFUNDED')
        .length;
  }

  int get failedCount {
    return payments.where((p) => p.status == 'FAILED').length;
  }

  int get pendingCount {
    return payments.where((p) => p.status == 'PENDING').length;
  }

  double get totalRefunded {
    return payments.fold(0.0, (sum, p) => sum + p.refundedAmount);
  }

  String get totalRefundedFormatted => '₹${_formatCurrency0(totalRefunded)}';

  double get successPercentage {
    final totalSettled = successfulCount + failedCount;
    if (totalSettled == 0) return 100.0;
    return (successfulCount / totalSettled) * 100.0;
  }

  String _formatCurrency0(double val) {
    final rounded = val.round();
    final s = rounded.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    var remaining = s.substring(0, s.length - 3);
    final chunks = <String>[];
    while (remaining.length > 2) {
      chunks.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) chunks.insert(0, remaining);
    return '${chunks.join(',')},$last3';
  }

  // ---------------------------------------------------------------------------
  // Filtering & Pagination Logic
  // ---------------------------------------------------------------------------
  List<PaymentItem> get filteredPayments {
    var list = payments.toList();

    // 1. Status Filter
    final status = selectedStatusFilter.value;
    if (status != 'All') {
      if (status == 'Refunded') {
        list = list
            .where(
              (p) => p.status == 'REFUNDED' || p.status == 'PARTIALLY_REFUNDED',
            )
            .toList();
      } else {
        list = list
            .where((p) => p.status.toUpperCase() == status.toUpperCase())
            .toList();
      }
    }

    // 2. Search Query (Payment #, Order ID, Customer Name, Email)
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((p) {
        return p.id.toLowerCase().contains(q) ||
            p.providerPaymentId.toLowerCase().contains(q) ||
            p.providerOrderId.toLowerCase().contains(q) ||
            p.customerName.toLowerCase().contains(q) ||
            p.customerEmail.toLowerCase().contains(q) ||
            p.subscriptionId.toLowerCase().contains(q);
      }).toList();
    }

    // 3. Date Range Filter
    final now = DateTime.now();
    switch (selectedDateRange.value) {
      case 'Last 30 Days':
        final cutoff = now.subtract(const Duration(days: 30));
        list = list.where((p) => p.createdAt.isAfter(cutoff)).toList();
        break;
      case 'This Month':
        list = list
            .where(
              (p) =>
                  p.createdAt.year == now.year &&
                  p.createdAt.month == now.month,
            )
            .toList();
        break;
      case 'Previous Month':
        final prev = DateTime(now.year, now.month - 1);
        list = list
            .where(
              (p) =>
                  p.createdAt.year == prev.year &&
                  p.createdAt.month == prev.month,
            )
            .toList();
        break;
      case 'All Time':
      default:
        break;
    }

    return list;
  }

  int get totalPages {
    final count = filteredPayments.length;
    if (count == 0) return 1;
    return (count / rowsPerPage.value).ceil();
  }

  List<PaymentItem> get paginatedPayments {
    final list = filteredPayments;
    final total = list.length;
    if (total == 0) return [];

    final start = (currentPage.value - 1) * rowsPerPage.value;
    if (start >= total) {
      currentPage.value = 1;
      return list.take(rowsPerPage.value).toList();
    }
    return list.skip(start).take(rowsPerPage.value).toList();
  }

  // ---------------------------------------------------------------------------
  // User Actions
  // ---------------------------------------------------------------------------
  void clearFilters() {
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
    selectedDateRange.value = 'Last 30 Days';
    currentPage.value = 1;
  }

  void onSearch(String q) {
    searchQuery.value = q;
    currentPage.value = 1;
  }

  void onStatusFilter(String s) {
    selectedStatusFilter.value = s;
    currentPage.value = 1;
  }

  void onDateRange(String r) {
    selectedDateRange.value = r;
    currentPage.value = 1;
  }

  void onPageSize(int size) {
    rowsPerPage.value = size;
    currentPage.value = 1;
  }

  void setPage(int p) {
    if (p >= 1 && p <= totalPages) {
      currentPage.value = p;
    }
  }

  void nextPage() {
    if (currentPage.value < totalPages) {
      currentPage.value++;
    }
  }

  void prevPage() {
    if (currentPage.value > 1) {
      currentPage.value--;
    }
  }

  void previousPage() => prevPage();

  void openPayment(PaymentItem p) {
    selectedPayment.value = p;
  }

  void closePayment() {
    selectedPayment.value = null;
  }

  void startRefund(PaymentItem p) {
    if (!p.canRefund) {
      showNotice(
        'Cannot issue refund for this transaction. Balance is already fully refunded.',
        tone: 'error',
      );
      return;
    }
    refundingPayment.value = p;
  }

  void closeRefundModal() {
    refundingPayment.value = null;
  }

  void confirmRefund(RefundResult result) {
    final target = refundingPayment.value;
    if (target == null) return;

    final index = payments.indexWhere((p) => p.id == target.id);
    if (index == -1) return;

    final newRefunded = target.refundedAmount + result.amount;
    final isFull = (target.amount - newRefunded) <= 0.01 || result.isFull;

    final newStatus = isFull ? 'REFUNDED' : 'PARTIALLY_REFUNDED';

    final refundEntry = PaymentRefundItem(
      id: DateTime.now().millisecondsSinceEpoch,
      providerRefundId: 'rfnd_${math.Random().nextInt(900000000) + 100000000}',
      amount: result.amount,
      currency: target.currency,
      reason: result.reason.isEmpty ? 'Admin initiated refund' : result.reason,
      status: 'PROCESSED',
      createdAt: DateTime.now(),
    );

    final updated = target.copyWith(
      status: newStatus,
      refundedAmount: newRefunded,
      refunds: [refundEntry, ...target.refunds],
    );

    payments[index] = updated;

    // Update selected payment if open in drawer
    if (selectedPayment.value?.id == target.id) {
      selectedPayment.value = updated;
    }

    refundingPayment.value = null;

    final amountStr = '₹${result.amount.toStringAsFixed(2)}';
    showNotice(
      isFull
          ? 'Full refund of $amountStr issued successfully. Subscription access has been revoked.'
          : 'Partial refund of $amountStr issued successfully. Customer retains subscription access.',
      tone: 'success',
    );
    _logger.i('Issued refund for ${target.id}: $result');
  }

  void exportCsv() {
    showNotice(
      'Payment ledger export queued. CSV download will begin shortly.',
      tone: 'success',
    );
  }

  void downloadReceipt(PaymentItem p) {
    showNotice(
      'Receipt for payment ${p.id} downloaded successfully.',
      tone: 'success',
    );
  }

  Future<void> retryPayment(PaymentItem p) async {
    if (PrototypeMode.enabled) {
      showNotice(
        'Payment ${p.id} verified (prototype — no API call).',
        tone: 'success',
      );
      return;
    }
    final numericSubId = int.tryParse(p.subscriptionId.trim());
    if (numericSubId == null) {
      showNotice(
        'Checkout order re-initiated for ${p.id}. Redirecting to payment gateway...',
        tone: 'info',
      );
      return;
    }

    final checkoutResp = await _subscriptionService.initiateCheckout(
      numericSubId,
    );
    if (!checkoutResp.success || checkoutResp.data == null) {
      return;
    }

    final payResult = await _razorpayService.openAndVerifyCheckout(
      checkoutData: checkoutResp.data!,
      subscriptionService: _subscriptionService,
      description: 'Retry payment ${p.id}',
    );

    if (payResult.isVerified) {
      showNotice(
        'Payment ${p.id} verified and subscription activated.',
        tone: 'success',
      );
    } else if (payResult.isCancelled) {
      showNotice(
        'Razorpay checkout was closed before completing payment ${p.id}.',
        tone: 'info',
      );
    } else {
      showNotice(
        payResult.errorMessage ?? 'Unable to verify retried payment.',
        tone: 'error',
      );
    }
  }

  void showNotice(String msg, {String tone = 'success'}) {
    noticeMessage.value = msg;
    noticeTone.value = tone;
    if (tone == 'success') {
      CustomSnackbar.showSuccess(message: msg);
    } else if (tone == 'error') {
      CustomSnackbar.showFailure(message: msg);
    } else {
      CustomSnackbar.showInfo(message: msg);
    }
  }

  void dismissNotice() {
    noticeMessage.value = '';
  }
}
