import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/invoice_service.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Representation of an invoice record in the Subsyra billing system.
class InvoiceItem {
  const InvoiceItem({
    this.invoiceNumericId,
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
    this.explicitTax,
    this.explicitTotal,
    this.createdAtDate,
    required this.status,
    required this.subscriptionId,
    this.paymentId,
  });

  final int? invoiceNumericId;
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
  final double? explicitTax;
  final double? explicitTotal;
  final DateTime? createdAtDate;
  final String status;
  final String subscriptionId;
  final String? paymentId;

  static const Map<String, String> _reasonLabels = {
    'SUBSCRIPTION_CREATE': 'Subscription Create',
    'SUBSCRIPTION_CYCLE': 'Renewal',
    'RENEWAL': 'Renewal',
    'PLAN_UPGRADE': 'Upgrade Proration',
    'UPGRADE_PRORATION': 'Upgrade Proration',
    'MANUAL_INVOICE': 'Manual Invoice',
  };

  static const Map<String, String> _lineTitles = {
    'SUBSCRIPTION_CREATE': 'Initial subscription activation',
    'SUBSCRIPTION_CYCLE': 'Subscription renewal',
    'RENEWAL': 'Subscription renewal',
    'PLAN_UPGRADE': 'Prorated plan upgrade',
    'UPGRADE_PRORATION': 'Prorated plan upgrade',
    'MANUAL_INVOICE': 'Manual billing invoice',
  };

  /// Maps a backend [InvoiceDto] into a UI-ready [InvoiceItem].
  factory InvoiceItem.fromDto(InvoiceDto dto) {
    final customerName = (dto.user?.fullName.trim().isNotEmpty == true)
        ? dto.user!.fullName
        : 'Customer #${dto.userId}';
    final customerEmail = dto.user?.emailAddress ?? '';
    final planTitle = (dto.planName?.trim().isNotEmpty == true)
        ? (dto.planName!.toLowerCase().contains('plan')
              ? dto.planName!
              : '${dto.planName!} Plan')
        : 'Subscription #${dto.subscriptionId}';

    return InvoiceItem(
      invoiceNumericId: dto.id,
      id: dto.id.toString(),
      number: dto.invoiceNumber,
      customerName: customerName,
      customerEmail: customerEmail,
      plan: planTitle,
      reasonKey: dto.billingReason,
      issuedDate: InvoicesController.formatDate(dto.createdAt),
      dueDate: InvoicesController.formatDate(
        dto.dueDate ?? dto.paidAt ?? dto.createdAt,
      ),
      paidOn: dto.paidAt != null
          ? InvoicesController.formatDate(dto.paidAt!)
          : null,
      subtotal: dto.subtotal / 100.0,
      explicitTax: dto.taxAmount / 100.0,
      explicitTotal: dto.totalAmount / 100.0,
      createdAtDate: dto.createdAt,
      status: dto.status.toUpperCase(),
      subscriptionId: '#SUB-${dto.subscriptionId}',
      paymentId: dto.paymentId != null ? 'pay_${dto.paymentId}' : null,
    );
  }

  String get customerInitial =>
      customerName.isNotEmpty ? customerName[0].toUpperCase() : 'C';

  String get reasonLabel => _reasonLabels[reasonKey] ?? reasonKey;

  String get lineTitle =>
      _lineTitles[reasonKey] ?? 'Subscription Billing Service';

  double get tax => explicitTax ?? (subtotal * 0.18);
  double get total => explicitTotal ?? (subtotal * 1.18);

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
      ? 'Paid on ${paidOn ?? dueDate} via ${paymentId ?? "Razorpay"}'
      : 'Payment due on $dueDate';

  InvoiceItem copyWith({String? status, String? paidOn, String? paymentId}) {
    return InvoiceItem(
      invoiceNumericId: invoiceNumericId,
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
      explicitTax: explicitTax,
      explicitTotal: explicitTotal,
      createdAtDate: createdAtDate,
      status: status ?? this.status,
      subscriptionId: subscriptionId,
      paymentId: paymentId ?? this.paymentId,
    );
  }
}

/// Controller managing business logic, live API synchronization, state, and actions for [InvoicesScreen].
class InvoicesController extends GetxController {
  final Logger logger = Logger();
  final InvoiceService _invoiceService = InvoiceService();

  // Search & Filters State
  final RxString searchQuery = ''.obs;
  final RxString selectedStatusFilter = 'All'.obs;
  final RxString selectedReasonFilter = 'All'.obs;
  final RxString selectedDateRange = 'Last 30 Days'.obs;

  // Pagination State
  final RxInt currentPage = 1.obs;
  final RxInt rowsPerPage = 10.obs;

  // Loading & Error States
  final RxBool isLoading = false.obs;
  final RxBool isProcessingAction = false.obs;
  final RxBool isSubmittingManualInvoice = false.obs;
  final RxBool hasLoadedFromApi = false.obs;
  final RxnString errorMessage = RxnString(null);
  final Rxn<InvoiceSummaryDto> summary = Rxn<InvoiceSummaryDto>(null);

  /// When set, list and KPI summary are scoped to this subscription (numeric backend id).
  final RxnInt filterSubscriptionId = RxnInt(null);

  // Drawer & Selection State
  final Rx<InvoiceItem?> selectedInvoice = Rx<InvoiceItem?>(null);
  final RxMap<String, String> statusOverrides = <String, String>{}.obs;

  // Notice & Feedback State
  final RxString noticeMessage = ''.obs;
  final RxString noticeTone = 'info'.obs;

  // Manual Invoice Modal Controllers
  final TextEditingController manualUserIdController = TextEditingController();
  final TextEditingController manualSubIdController = TextEditingController();
  final TextEditingController manualSubtotalController =
      TextEditingController();
  final TextEditingController manualTaxController = TextEditingController(
    text: '0',
  );
  final RxString manualInvoiceStatus = 'OPEN'.obs;

  // Fallback / Initial Mock Dataset (used in unit/widget tests & initial render)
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
    final isTest = WidgetsBinding.instance.runtimeType.toString().contains(
      'Test',
    );
    if (!isTest) {
      fetchInvoicesData();
    }
  }

  @override
  void onClose() {
    manualUserIdController.dispose();
    manualSubIdController.dispose();
    manualSubtotalController.dispose();
    manualTaxController.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // API Integration: Fetch Invoices & Summary KPIs
  // ---------------------------------------------------------------------------
  Future<void> fetchInvoicesData({bool silent = false}) async {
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

      final range = _resolveDateBounds(selectedDateRange.value);

      final subscriptionId = filterSubscriptionId.value;

      final results = await Future.wait([
        _invoiceService.getInvoices(
          subscriptionId: subscriptionId,
          startDate: range.$1,
          endDate: range.$2,
        ),
        _invoiceService.getInvoiceSummary(
          subscriptionId: subscriptionId,
          startDate: range.$1,
          endDate: range.$2,
        ),
      ]);

      final listResponse = results[0] as ApiResponse<List<InvoiceDto>>;
      final summaryResponse = results[1] as ApiResponse<InvoiceSummaryDto>;

      if (listResponse.success && listResponse.data != null) {
        final mapped = listResponse.data!.map(InvoiceItem.fromDto).toList();
        invoicesList.assignAll(mapped);
        statusOverrides.clear();
        hasLoadedFromApi.value = true;

        final selected = selectedInvoice.value;
        if (selected?.invoiceNumericId != null) {
          selectedInvoice.value = mapped.firstWhereOrNull(
            (i) => i.invoiceNumericId == selected!.invoiceNumericId,
          );
        }
      } else {
        errorMessage.value =
            listResponse.message ?? 'Failed to load invoices.';
      }

      if (summaryResponse.success && summaryResponse.data != null) {
        summary.value = summaryResponse.data;
      }
    } catch (e, stack) {
      logger.e('Error fetching invoices: $e', error: e, stackTrace: stack);
      errorMessage.value = 'Failed to load invoices: $e';
    } finally {
      isLoading.value = false;
    }
  }

  static String formatDate(DateTime dt) {
    final d = dt.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day.$month.${d.year}';
  }

  (DateTime?, DateTime?) _resolveDateBounds(String rangeLabel) {
    final now = DateTime.now().toUtc();
    switch (rangeLabel) {
      case 'Last 30 Days':
        return (now.subtract(const Duration(days: 30)), null);
      case 'This Month':
        return (DateTime.utc(now.year, now.month, 1), null);
      case 'Previous Month':
        final startPrev = DateTime.utc(now.year, now.month - 1, 1);
        final endPrev = DateTime.utc(now.year, now.month, 1).subtract(
          const Duration(seconds: 1),
        );
        return (startPrev, endPrev);
      case 'All Time':
      default:
        return (null, null);
    }
  }

  // ---------------------------------------------------------------------------
  // Reactive Computations
  // ---------------------------------------------------------------------------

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
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.totalInvoicedAmount / 100.0;
    }
    return effectiveInvoices
        .where((inv) => inv.status != 'DRAFT' && inv.status != 'VOID')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  double get collectedPaidAmount {
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.collectedPaidAmount / 100.0;
    }
    return effectiveInvoices
        .where((inv) => inv.status == 'PAID')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  double get pendingOpenAmount {
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.pendingOpenAmount / 100.0;
    }
    return effectiveInvoices
        .where((inv) => inv.status == 'OPEN')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  double get uncollectibleAmount {
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.uncollectibleAmount / 100.0;
    }
    return effectiveInvoices
        .where((inv) => inv.status == 'UNCOLLECTIBLE')
        .fold(0.0, (sum, inv) => sum + inv.total);
  }

  int get openCount {
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.openCount;
    }
    return effectiveInvoices.where((inv) => inv.status == 'OPEN').length;
  }

  int get badCount {
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.uncollectibleCount;
    }
    return effectiveInvoices
        .where((inv) => inv.status == 'UNCOLLECTIBLE')
        .length;
  }

  int get collectedPercentage {
    if (hasLoadedFromApi.value && summary.value != null) {
      return summary.value!.collectedPercentage;
    }
    final invoiced = totalInvoicedAmount;
    if (invoiced == 0) return 0;
    return ((collectedPaidAmount / invoiced) * 100).round();
  }

  bool get isPositiveGrowth =>
      (summary.value?.growthPercentage ?? 12.0) >= 0;

  String get growthBadgeLabel {
    if (hasLoadedFromApi.value && summary.value != null) {
      final g = summary.value!.growthPercentage;
      final arrow = g >= 0 ? '↗' : '↘';
      final absStr = g.abs().toStringAsFixed(g % 1 == 0 ? 0 : 1);
      return '$arrow $absStr%';
    }
    return '↗ 12%';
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
    currentPage.value = 1;
    if (hasLoadedFromApi.value) {
      fetchInvoicesData();
    } else {
      showNotice('Filtered for date range: $range.', tone: 'info');
    }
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

  /// Scopes the ledger to one subscription (e.g. from My Subscriptions → View Invoices).
  void applySubscriptionFilter(int? subscriptionId, {bool refresh = true}) {
    filterSubscriptionId.value = subscriptionId;
    currentPage.value = 1;
    if (refresh) {
      fetchInvoicesData();
    }
  }

  void clearSubscriptionFilter({bool refresh = true}) {
    applySubscriptionFilter(null, refresh: refresh);
  }

  Future<void> openInvoice(InvoiceItem item) async {
    final id = item.invoiceNumericId;
    if (id != null && !PrototypeMode.enabled) {
      isProcessingAction.value = true;
      final resp = await _invoiceService.getInvoiceById(id);
      isProcessingAction.value = false;
      if (resp.success && resp.data != null) {
        selectedInvoice.value = InvoiceItem.fromDto(resp.data!);
        return;
      }
    }
    selectedInvoice.value = item;
  }

  void closeInvoice() {
    selectedInvoice.value = null;
  }

  Future<void> exportCsv() async {
    final count = filteredInvoices.length;
    if (!hasLoadedFromApi.value) {
      showNotice('Exporting $count invoices to CSV.', tone: 'info');
      return;
    }

    isProcessingAction.value = true;
    final range = _resolveDateBounds(selectedDateRange.value);
    final resp = await _invoiceService.exportCsv(
      subscriptionId: filterSubscriptionId.value,
      status: selectedStatusFilter.value,
      search: searchQuery.value,
      startDate: range.$1,
      endDate: range.$2,
    );
    isProcessingAction.value = false;

    if (resp.success && resp.data != null) {
      await Clipboard.setData(ClipboardData(text: resp.data!));
      showNotice(
        'Exported $count invoices CSV to clipboard.',
        tone: 'success',
      );
    }
  }

  /// Callback invoked by LandingScreen topbar or screen button.
  final RxBool isCreateModalRequested = false.obs;

  void createManualInvoice() {
    if (!hasLoadedFromApi.value) {
      showNotice('Manual invoice creation dialog opened.', tone: 'info');
    }
    manualUserIdController.clear();
    manualSubIdController.clear();
    manualSubtotalController.clear();
    manualTaxController.text = '0';
    manualInvoiceStatus.value = 'OPEN';
    isCreateModalRequested.value = true;
  }

  Future<bool> submitManualInvoice() async {
    final userId = int.tryParse(manualUserIdController.text.trim());
    final subId = int.tryParse(manualSubIdController.text.trim());
    final subtotalRupees = double.tryParse(
      manualSubtotalController.text.trim(),
    );
    final taxRupees =
        double.tryParse(manualTaxController.text.trim()) ?? 0.0;

    if (userId == null ||
        subId == null ||
        subtotalRupees == null ||
        subtotalRupees <= 0) {
      CustomSnackbar.showWarning(
        title: 'Invalid Invoice Details',
        message:
            'Please provide valid Customer ID, Subscription ID, and positive Subtotal.',
      );
      return false;
    }

    if (PrototypeMode.enabled) {
      isCreateModalRequested.value = false;
      showNotice(
        'Manual invoice created (prototype — no API call).',
        tone: 'success',
      );
      return true;
    }

    isSubmittingManualInvoice.value = true;
    final resp = await _invoiceService.createManualInvoice(
      userId: userId,
      subscriptionId: subId,
      subtotalPaise: (subtotalRupees * 100).round(),
      taxAmountPaise: (taxRupees * 100).round(),
      status: manualInvoiceStatus.value,
    );
    isSubmittingManualInvoice.value = false;

    if (resp.success && resp.data != null) {
      isCreateModalRequested.value = false;
      showNotice(
        'Created manual invoice ${resp.data!.invoiceNumber}.',
        tone: 'success',
      );
      await fetchInvoicesData(silent: true);
      return true;
    }
    return false;
  }

  Future<void> downloadReceipt(InvoiceItem item) async {
    final id = item.invoiceNumericId;
    if (id == null) {
      showNotice('Receipt for ${item.number} is not available yet.', tone: 'info');
      return;
    }

    isProcessingAction.value = true;
    final resp = await _invoiceService.getReceiptHtml(id);
    isProcessingAction.value = false;

    if (resp.success && resp.data != null) {
      await Clipboard.setData(ClipboardData(text: resp.data!));
      showNotice(
        'Printable receipt for ${item.number} copied to clipboard.',
        tone: 'success',
      );
    }
  }

  Future<void> downloadPdf(InvoiceItem item) => downloadReceipt(item);

  Future<void> printInvoice(InvoiceItem item) async {
    await downloadPdf(item);
  }

  Future<void> resendReceipt(InvoiceItem item) async {
    final id = item.invoiceNumericId;
    if (id == null) {
      showNotice(
        'Receipt for ${item.number} sent to ${item.customerEmail}.',
        tone: 'info',
      );
      return;
    }

    isProcessingAction.value = true;
    final resp = await _invoiceService.resendReceipt(id);
    isProcessingAction.value = false;

    if (resp.success) {
      showNotice(
        resp.message ??
            'Receipt for ${item.number} sent to ${item.customerEmail}.',
        tone: 'success',
      );
    }
  }

  Future<void> _runStatusMutation({
    required InvoiceItem item,
    required String fallbackStatus,
    required String fallbackNotice,
    required Future<ApiResponse<InvoiceDto>> Function(int id) apiCall,
  }) async {
    final id = item.invoiceNumericId;
    if (id == null || PrototypeMode.enabled) {
      statusOverrides[item.id] = fallbackStatus;
      selectedInvoice.value = null;
      showNotice(fallbackNotice, tone: 'success');
      return;
    }

    isProcessingAction.value = true;
    final resp = await apiCall(id);
    isProcessingAction.value = false;

    if (resp.success) {
      selectedInvoice.value = null;
      showNotice(resp.message ?? fallbackNotice, tone: 'success');
      await fetchInvoicesData(silent: true);
    }
  }

  Future<void> markAsPaid(InvoiceItem item) => _runStatusMutation(
    item: item,
    fallbackStatus: 'PAID',
    fallbackNotice: '${item.number} was marked as paid.',
    apiCall: _invoiceService.markAsPaid,
  );

  Future<void> voidInvoice(InvoiceItem item) => _runStatusMutation(
    item: item,
    fallbackStatus: 'VOID',
    fallbackNotice: '${item.number} was voided.',
    apiCall: _invoiceService.voidInvoice,
  );

  void showNotice(String text, {String tone = 'info'}) {
    noticeMessage.value = text;
    noticeTone.value = tone;
    if (tone == 'success') {
      CustomSnackbar.showSuccess(message: text);
    } else if (tone == 'error') {
      CustomSnackbar.showFailure(message: text);
    } else {
      CustomSnackbar.showInfo(message: text);
    }
  }

  void dismissNotice() {
    noticeMessage.value = '';
  }
}
