import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Representation of an invoice record in the Subsyra billing system.
class InvoiceItem {
  const InvoiceItem({
    required this.id,
    required this.number,
    required this.customerName,
    required this.customerEmail,
    required this.plan,
    required this.reasonKey,
    required this.issuedDate,
    required this.dueDate,
    this.paidOn,
    required this.subtotal,
    required this.status,
    required this.subscriptionId,
    this.paymentId,
  });

  final String id;
  final String number;
  final String customerName;
  final String customerEmail;
  final String plan;
  final String reasonKey;
  final String issuedDate;
  final String dueDate;
  final String? paidOn;
  final double subtotal;
  final String status;
  final String subscriptionId;
  final String? paymentId;

  String get customerInitial =>
      customerName.isNotEmpty ? customerName[0].toUpperCase() : 'C';

  String get reasonLabel {
    switch (reasonKey) {
      case 'SUBSCRIPTION_CREATE':
        return 'Subscription Create';
      case 'RENEWAL':
        return 'Renewal';
      case 'UPGRADE_PRORATION':
        return 'Upgrade Proration';
      default:
        return reasonKey;
    }
  }

  String get lineTitle {
    switch (reasonKey) {
      case 'SUBSCRIPTION_CREATE':
        return 'Initial subscription activation';
      case 'RENEWAL':
        return 'Subscription renewal';
      case 'UPGRADE_PRORATION':
        return 'Prorated plan upgrade';
      default:
        return 'Subscription Billing Service';
    }
  }

  double get tax => subtotal * 0.18;
  double get total => subtotal * 1.18;

  String get subtotalFormatted => '₹${subtotal.toStringAsFixed(2)}';
  String get taxFormatted => '₹${tax.toStringAsFixed(2)}';
  String get totalFormatted => '₹${total.toStringAsFixed(2)}';

  Color get statusBackgroundColor {
    switch (status) {
      case 'PAID':
        return AppColors.successContainer;
      case 'OPEN':
        return AppColors.warningContainer;
      case 'UNCOLLECTIBLE':
        return AppColors.dangerContainer;
      case 'VOID':
        return AppColors.badgeDarkBackground;
      case 'DRAFT':
      default:
        return AppColors.lightSurface;
    }
  }

  Color get statusForegroundColor {
    switch (status) {
      case 'PAID':
        return AppColors.successText;
      case 'OPEN':
        return AppColors.warningText;
      case 'UNCOLLECTIBLE':
        return AppColors.dangerText;
      case 'VOID':
        return AppColors.badgeDarkText;
      case 'DRAFT':
      default:
        return AppColors.textSecondaryLight;
    }
  }

  BorderSide? get statusBorder {
    if (status == 'DRAFT') {
      return const BorderSide(color: AppColors.lightBorder);
    }
    return null;
  }

  bool get canAct => status == 'OPEN' || status == 'DRAFT';

  String get paidLabel => status == 'PAID'
      ? 'Paid on ${paidOn ?? dueDate} via ${paymentId ?? "Credit Card"}'
      : 'Payment due on $dueDate';

  InvoiceItem copyWith({String? status, String? paidOn, String? paymentId}) {
    return InvoiceItem(
      id: id,
      number: number,
      customerName: customerName,
      customerEmail: customerEmail,
      plan: plan,
      reasonKey: reasonKey,
      issuedDate: issuedDate,
      dueDate: dueDate,
      paidOn: paidOn ?? this.paidOn,
      subtotal: subtotal,
      status: status ?? this.status,
      subscriptionId: subscriptionId,
      paymentId: paymentId ?? this.paymentId,
    );
  }
}

/// Controller managing business logic, state, and actions for [InvoicesScreen].
class InvoicesController extends GetxController {
  final Logger logger = Logger();

  // Search & Filters State
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusFilter = 'All'.obs;
  final RxString selectedReasonFilter = 'All'.obs;
  final RxString selectedDateRange = 'Last 30 Days'.obs;

  // Pagination State
  final RxInt currentPage = 1.obs;
  final RxInt rowsPerPage = 10.obs;

  // Drawer & Selection State
  final Rx<InvoiceItem?> selectedInvoice = Rx<InvoiceItem?>(null);
  final RxMap<String, String> statusOverrides = <String, String>{}.obs;

  // Notice & Feedback State
  final RxString noticeMessage = ''.obs;
  final RxString noticeTone = 'info'.obs;

  // Primary Invoice Dataset
  final RxList<InvoiceItem> invoicesList = <InvoiceItem>[
    const InvoiceItem(
      id: 'INV-20261024-1042',
      number: 'INV-20261024-1042',
      customerName: 'Aarav Mehta',
      customerEmail: 'aarav@northwind.example',
      plan: 'Enterprise Plan',
      reasonKey: 'SUBSCRIPTION_CREATE',
      issuedDate: '24.10.2026',
      dueDate: '24.11.2026',
      paidOn: '24.10.2026',
      subtotal: 4999.0,
      status: 'PAID',
      subscriptionId: 'SUB-1042',
      paymentId: 'pay_PkX1cD',
    ),
    const InvoiceItem(
      id: 'INV-20261022-1041',
      number: 'INV-20261022-1041',
      customerName: 'Diya Rao',
      customerEmail: 'diya@acme-studio.example',
      plan: 'Growth Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '22.10.2026',
      dueDate: '22.11.2026',
      paidOn: '22.10.2026',
      subtotal: 1499.0,
      status: 'PAID',
      subscriptionId: 'SUB-1041',
      paymentId: 'pay_Ojm9uE',
    ),
    const InvoiceItem(
      id: 'INV-20261019-1039',
      number: 'INV-20261019-1039',
      customerName: 'Kabir Shah',
      customerEmail: 'kabir@orbithealth.example',
      plan: 'Growth Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '19.10.2026',
      dueDate: '26.10.2026',
      subtotal: 1499.0,
      status: 'OPEN',
      subscriptionId: 'SUB-1039',
    ),
    const InvoiceItem(
      id: 'INV-20261018-1038',
      number: 'INV-20261018-1038',
      customerName: 'Ishita Nair',
      customerEmail: 'ishita@brightloop.example',
      plan: 'Starter Plan',
      reasonKey: 'SUBSCRIPTION_CREATE',
      issuedDate: '18.10.2026',
      dueDate: '18.11.2026',
      subtotal: 499.0,
      status: 'DRAFT',
      subscriptionId: 'SUB-1040',
    ),
    const InvoiceItem(
      id: 'INV-20261015-1036',
      number: 'INV-20261015-1036',
      customerName: 'Meera Kapoor',
      customerEmail: 'meera@lumenmedia.example',
      plan: 'Enterprise Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '15.10.2026',
      dueDate: '15.11.2026',
      subtotal: 4999.0,
      status: 'VOID',
      subscriptionId: 'SUB-1037',
    ),
    const InvoiceItem(
      id: 'INV-20261012-1034',
      number: 'INV-20261012-1034',
      customerName: 'Arjun Patel',
      customerEmail: 'arjun@helixlogistics.example',
      plan: 'Growth Plan',
      reasonKey: 'UPGRADE_PRORATION',
      issuedDate: '12.10.2026',
      dueDate: '19.10.2026',
      paidOn: '12.10.2026',
      subtotal: 1250.0,
      status: 'PAID',
      subscriptionId: 'SUB-1033',
      paymentId: 'pay_Nhg2tW',
    ),
    const InvoiceItem(
      id: 'INV-20261010-1033',
      number: 'INV-20261010-1033',
      customerName: 'Ananya Das',
      customerEmail: 'ananya@kestrel.example',
      plan: 'Starter Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '10.10.2026',
      dueDate: '10.11.2026',
      paidOn: '10.10.2026',
      subtotal: 499.0,
      status: 'PAID',
      subscriptionId: 'SUB-1035',
      paymentId: 'pay_Mgf7pL',
    ),
    const InvoiceItem(
      id: 'INV-20261008-1031',
      number: 'INV-20261008-1031',
      customerName: 'Rahul Verma',
      customerEmail: 'rahul@tidepool.example',
      plan: 'Growth Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '08.10.2026',
      dueDate: '15.10.2026',
      subtotal: 1499.0,
      status: 'UNCOLLECTIBLE',
      subscriptionId: 'SUB-1031',
    ),
    const InvoiceItem(
      id: 'INV-20261005-1029',
      number: 'INV-20261005-1029',
      customerName: 'Vikram Singh',
      customerEmail: 'vikram@vantage.example',
      plan: 'Growth Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '05.10.2026',
      dueDate: '05.11.2026',
      paidOn: '05.10.2026',
      subtotal: 1499.0,
      status: 'PAID',
      subscriptionId: 'SUB-1036',
      paymentId: 'pay_Lfe6oK',
    ),
    const InvoiceItem(
      id: 'INV-20261003-1027',
      number: 'INV-20261003-1027',
      customerName: 'Neha Joshi',
      customerEmail: 'neha@sparkdesign.example',
      plan: 'Starter Plan',
      reasonKey: 'SUBSCRIPTION_CREATE',
      issuedDate: '03.10.2026',
      dueDate: '03.11.2026',
      paidOn: '03.10.2026',
      subtotal: 499.0,
      status: 'PAID',
      subscriptionId: 'SUB-1027',
      paymentId: 'pay_Kde5nJ',
    ),
    const InvoiceItem(
      id: 'INV-20260930-1024',
      number: 'INV-20260930-1024',
      customerName: 'Aarav Mehta',
      customerEmail: 'aarav@northwind.example',
      plan: 'Enterprise Plan',
      reasonKey: 'RENEWAL',
      issuedDate: '30.09.2026',
      dueDate: '30.10.2026',
      paidOn: '30.09.2026',
      subtotal: 4999.0,
      status: 'PAID',
      subscriptionId: 'SUB-1042',
      paymentId: 'pay_Jcd4mH',
    ),
    const InvoiceItem(
      id: 'INV-20260928-1022',
      number: 'INV-20260928-1022',
      customerName: 'Diya Rao',
      customerEmail: 'diya@acme-studio.example',
      plan: 'Growth Plan',
      reasonKey: 'UPGRADE_PRORATION',
      issuedDate: '28.09.2026',
      dueDate: '05.10.2026',
      subtotal: 1250.0,
      status: 'OPEN',
      subscriptionId: 'SUB-1041',
    ),
  ].obs;

  @override
  void onInit() {
    super.onInit();
    logger.i(
      'InvoicesController initialized with ${invoicesList.length} invoices',
    );
  }

  // ---------------------------------------------------------------------------
  // Reactive Computations
  // ---------------------------------------------------------------------------

  /// Invoices with localized runtime status overrides applied.
  List<InvoiceItem> get effectiveInvoices {
    return invoicesList.map((inv) {
      final override = statusOverrides[inv.id];
      if (override != null) {
        return inv.copyWith(
          status: override,
          paidOn: override == 'PAID' ? inv.dueDate : inv.paidOn,
        );
      }
      return inv;
    }).toList();
  }

  /// Invoices filtered by status pill tab, reason dropdown, and search query.
  List<InvoiceItem> get filteredInvoices {
    final status = selectedStatusFilter.value;
    final reason = selectedReasonFilter.value;
    final q = searchQuery.value.trim().toLowerCase();

    return effectiveInvoices.where((inv) {
      final matchesStatus = status == 'All' || inv.status == status;
      final matchesReason = reason == 'All' || inv.reasonLabel == reason;
      final matchesQuery =
          q.isEmpty ||
          inv.number.toLowerCase().contains(q) ||
          inv.customerName.toLowerCase().contains(q) ||
          inv.customerEmail.toLowerCase().contains(q);

      return matchesStatus && matchesReason && matchesQuery;
    }).toList();
  }

  int get totalInvoices => filteredInvoices.length;

  int get totalPages {
    final count = filteredInvoices.length;
    if (count == 0) return 1;
    return (count / rowsPerPage.value).ceil();
  }

  List<InvoiceItem> get paginatedInvoices {
    final list = filteredInvoices;
    final total = list.length;
    if (total == 0) return [];

    final start = (currentPage.value - 1) * rowsPerPage.value;
    if (start >= total) {
      currentPage.value = 1;
      return list.take(rowsPerPage.value).toList();
    }
    return list.skip(start).take(rowsPerPage.value).toList();
  }

  String get rangeLabel {
    final total = filteredInvoices.length;
    if (total == 0) return 'No results';
    final start = (currentPage.value - 1) * rowsPerPage.value + 1;
    final end = math.min(currentPage.value * rowsPerPage.value, total);
    return 'Showing $start–$end of $total invoices';
  }

  // ---------------------------------------------------------------------------
  // KPI Metrics Calculation
  // ---------------------------------------------------------------------------

  double get totalInvoicedAmount {
    return effectiveInvoices
        .where((inv) => inv.status != 'DRAFT' && inv.status != 'VOID')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  double get collectedPaidAmount {
    return effectiveInvoices
        .where((inv) => inv.status == 'PAID')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  double get pendingOpenAmount {
    return effectiveInvoices
        .where((inv) => inv.status == 'OPEN')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  double get uncollectibleAmount {
    return effectiveInvoices
        .where((inv) => inv.status == 'UNCOLLECTIBLE')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  int get openCount =>
      effectiveInvoices.where((inv) => inv.status == 'OPEN').length;

  int get badCount =>
      effectiveInvoices.where((inv) => inv.status == 'UNCOLLECTIBLE').length;

  int get collectedPercentage {
    final invoiced = totalInvoicedAmount;
    if (invoiced == 0) return 0;
    return ((collectedPaidAmount / invoiced) * 100).round();
  }

  String formatCurrency0(double amount) {
    return '₹${amount.round().toString().replaceAllMapped(RegExp(r'(\d+?)(?=(\d\d)+(\d)(?!\d))(\.\d+)?'), (Match m) => '${m[1]},')}';
  }

  // ---------------------------------------------------------------------------
  // Status Filter Tabs
  // ---------------------------------------------------------------------------

  List<CustomFilterTabItem<String>> get statusTabs {
    final all = effectiveInvoices;
    return [
      CustomFilterTabItem<String>(
        value: 'All',
        label: 'All',
        count: all.length,
      ),
      CustomFilterTabItem<String>(
        value: 'PAID',
        label: 'Paid',
        count: all.where((i) => i.status == 'PAID').length,
      ),
      CustomFilterTabItem<String>(
        value: 'OPEN',
        label: 'Open',
        count: all.where((i) => i.status == 'OPEN').length,
      ),
      CustomFilterTabItem<String>(
        value: 'DRAFT',
        label: 'Draft',
        count: all.where((i) => i.status == 'DRAFT').length,
      ),
      CustomFilterTabItem<String>(
        value: 'UNCOLLECTIBLE',
        label: 'Uncollectible',
        count: all.where((i) => i.status == 'UNCOLLECTIBLE').length,
      ),
      CustomFilterTabItem<String>(
        value: 'VOID',
        label: 'Void',
        count: all.where((i) => i.status == 'VOID').length,
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Action Handlers
  // ---------------------------------------------------------------------------

  void onSearch(String q) {
    searchQuery.value = q;
    currentPage.value = 1;
  }

  void onStatusFilter(String status) {
    selectedStatusFilter.value = status;
    currentPage.value = 1;
  }

  void onReasonFilter(String reason) {
    selectedReasonFilter.value = reason;
    currentPage.value = 1;
  }

  void onDateRange(String range) {
    selectedDateRange.value = range;
    showNotice('Filtered for date range: $range.', tone: 'info');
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

  void clearFilters() {
    searchQuery.value = '';
    selectedStatusFilter.value = 'All';
    selectedReasonFilter.value = 'All';
    currentPage.value = 1;
  }

  void openInvoice(InvoiceItem item) {
    selectedInvoice.value = item;
  }

  void closeInvoice() {
    selectedInvoice.value = null;
  }

  void exportCsv() {
    final count = filteredInvoices.length;
    showNotice('Exporting $count invoices to CSV.', tone: 'info');
  }

  void createManualInvoice() {
    showNotice('Manual invoice creation dialog opened.', tone: 'info');
  }

  void downloadPdf(InvoiceItem item) {
    showNotice('Downloading PDF for ${item.number}.', tone: 'info');
  }

  void printInvoice(InvoiceItem item) {
    showNotice('Preparing ${item.number} for printing.', tone: 'info');
  }

  void resendReceipt(InvoiceItem item) {
    showNotice(
      'Receipt for ${item.number} sent to ${item.customerEmail}.',
      tone: 'info',
    );
  }

  void markAsPaid(InvoiceItem item) {
    statusOverrides[item.id] = 'PAID';
    selectedInvoice.value = null;
    showNotice('${item.number} was marked as paid.', tone: 'success');
  }

  void voidInvoice(InvoiceItem item) {
    statusOverrides[item.id] = 'VOID';
    selectedInvoice.value = null;
    showNotice('${item.number} was voided.', tone: 'success');
  }

  void showNotice(String text, {String tone = 'info'}) {
    noticeMessage.value = text;
    noticeTone.value = tone;
  }

  void dismissNotice() {
    noticeMessage.value = '';
  }
}
