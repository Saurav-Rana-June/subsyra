import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/subscription_service.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Timeline event data structure for subscription activity tracking.
class SubscriptionActivityEvent {
  final String title;
  final String text;
  final String date;
  final Color dotColor;
  final Color ringColor;
  final bool hasLine;

  const SubscriptionActivityEvent({
    required this.title,
    required this.text,
    required this.date,
    required this.dotColor,
    required this.ringColor,
    required this.hasLine,
  });

  static const Map<String, List<Color>> _variantColors = {
    'success': [AppColors.success, AppColors.successContainer],
    'warning': [AppColors.accentOrange, AppColors.warningContainer],
    'danger': [AppColors.danger, AppColors.dangerContainer],
    'info': [AppColors.primaryDark, AppColors.infoContainer],
    'neutral': [AppColors.primaryDark, AppColors.lightBorder],
  };

  factory SubscriptionActivityEvent.fromDto(
    SubscriptionActivityDto dto, {
    required bool hasLine,
  }) {
    final palette =
        _variantColors[dto.variant] ?? _variantColors['neutral']!;
    return SubscriptionActivityEvent(
      title: dto.title,
      text: dto.description,
      date: SubscriptionsController.formatDate(dto.timestamp),
      dotColor: palette[0],
      ringColor: palette[1],
      hasLine: hasLine,
    );
  }
}

/// Invoice line data structure for billing history table.
class SubscriptionInvoiceRecord {
  final int? invoiceId;
  final String id;
  final String date;
  final String amount;
  final String status;
  final InvoiceDto? dto;

  const SubscriptionInvoiceRecord({
    this.invoiceId,
    required this.id,
    required this.date,
    required this.amount,
    required this.status,
    this.dto,
  });

  static const Map<String, String> _statusMap = {
    'PAID': 'Paid',
    'PENDING': 'Pending',
    'FAILED': 'Failed',
    'REFUNDED': 'Refunded',
  };

  factory SubscriptionInvoiceRecord.fromDto(InvoiceDto dto) {
    final rupees = dto.totalAmount / 100.0;
    return SubscriptionInvoiceRecord(
      invoiceId: dto.id,
      id: dto.invoiceNumber,
      date: SubscriptionsController.formatDate(dto.paidAt ?? dto.createdAt),
      amount: '${SubscriptionsController.formatRupees(rupees)}.00',
      status: _statusMap[dto.status.toUpperCase()] ?? dto.status,
      dto: dto,
    );
  }
}

/// Controller managing business logic, live details API sync, and actions
/// for [SubscriptionDetailsView].
class SubscriptionDetailsController extends GetxController {
  final SubscriptionService _subscriptionService = SubscriptionService();

  // ---------------------------------------------------------------------------
  // Reactive States
  // ---------------------------------------------------------------------------
  final Rx<SubscriptionItem?> currentSubscription = Rx<SubscriptionItem?>(null);
  final RxBool isLoadingDetails = false.obs;
  final RxBool isSavingPaymentMethod = false.obs;
  final RxBool hasLoadedDetailsFromApi = false.obs;
  final RxnString detailsError = RxnString(null);

  final Rx<PaymentMethodDto?> paymentMethod = Rx<PaymentMethodDto?>(null);
  final RxList<InvoiceDto> apiInvoices = <InvoiceDto>[].obs;
  final RxList<SubscriptionInvoiceRecord> invoices =
      RxList<SubscriptionInvoiceRecord>(defaultInvoices);
  final RxList<SubscriptionActivityEvent> events =
      RxList<SubscriptionActivityEvent>(defaultEvents);

  // Payment method editor controllers
  final RxString selectedPaymentMethodType = 'CARD'.obs;
  final TextEditingController pmLabelController = TextEditingController();
  final TextEditingController pmLast4Controller = TextEditingController();
  final TextEditingController pmExpiryController = TextEditingController();

  int? _lastLoadedSubId;

  bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  // ---------------------------------------------------------------------------
  // Static Mock Fallbacks (Used during offline/widget-test mode)
  // ---------------------------------------------------------------------------
  static const List<SubscriptionInvoiceRecord> defaultInvoices = [
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0108',
      date: '10.10.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0097',
      date: '10.09.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0086',
      date: '10.08.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
    SubscriptionInvoiceRecord(
      id: 'INV-2026-0075',
      date: '10.07.2026',
      amount: '₹4,999.00',
      status: 'Paid',
    ),
  ];

  static const List<SubscriptionActivityEvent> defaultEvents = [
    SubscriptionActivityEvent(
      title: 'Downgrade scheduled',
      text: 'Plan will change to Growth at the end of this cycle.',
      date: '24.10.2026',
      dotColor: AppColors.accentOrange,
      ringColor: AppColors.warningContainer,
      hasLine: true,
    ),
    SubscriptionActivityEvent(
      title: 'Subscription renewed',
      text: '₹4,999 paid, invoice INV-2026-0108.',
      date: '10.10.2026',
      dotColor: AppColors.primaryDark,
      ringColor: AppColors.lightBorder,
      hasLine: true,
    ),
    SubscriptionActivityEvent(
      title: 'Subscription renewed',
      text: '₹4,999 paid, invoice INV-2026-0097.',
      date: '10.09.2026',
      dotColor: AppColors.primaryDark,
      ringColor: AppColors.lightBorder,
      hasLine: true,
    ),
    SubscriptionActivityEvent(
      title: 'Subscription created',
      text: 'Started on the Enterprise plan.',
      date: '10.03.2026',
      dotColor: AppColors.primaryDark,
      ringColor: AppColors.lightBorder,
      hasLine: false,
    ),
  ];

  @override
  void onClose() {
    pmLabelController.dispose();
    pmLast4Controller.dispose();
    pmExpiryController.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Subscription Resolution & Live API Sync
  // ---------------------------------------------------------------------------
  void setSubscription(SubscriptionItem? sub) {
    currentSubscription.value = sub;
    final subId = sub?.subscriptionId;
    if (subId != null && subId != _lastLoadedSubId && !_isTestEnv) {
      fetchDetails(subId);
    } else if (subId == null) {
      _lastLoadedSubId = null;
      hasLoadedDetailsFromApi.value = false;
      paymentMethod.value = null;
      apiInvoices.clear();
      invoices.assignAll(defaultInvoices);
      events.assignAll(defaultEvents);
    }
  }

  Future<void> fetchDetails(int subscriptionId, {bool silent = false}) async {
    if (PrototypeMode.guardFetch(
      silent: silent,
      setLoading: (v) => isLoadingDetails.value = v,
    )) {
      return;
    }
    try {
      _lastLoadedSubId = subscriptionId;
      if (!silent) {
        isLoadingDetails.value = true;
      }
      detailsError.value = null;

      final response = await _subscriptionService.getSubscriptionDetails(
        subscriptionId,
      );

      if (response.success && response.data != null) {
        final details = response.data!;
        final mappedSub = SubscriptionItem.fromDto(details.subscription);
        currentSubscription.value = mappedSub;
        hasLoadedDetailsFromApi.value = true;

        // Sync back into parent SubscriptionsController if registered
        if (Get.isRegistered<SubscriptionsController>()) {
          final parent = Get.find<SubscriptionsController>();
          if (parent.selectedSubscription.value?.subscriptionId ==
              subscriptionId) {
            parent.selectedSubscription.value = mappedSub;
          }
          final idx = parent.subscriptionsList.indexWhere(
            (s) => s.subscriptionId == subscriptionId,
          );
          if (idx >= 0) {
            parent.subscriptionsList[idx] = mappedSub;
          }
        }

        apiInvoices.assignAll(details.invoices);
        invoices.assignAll(
          details.invoices.map(SubscriptionInvoiceRecord.fromDto).toList(),
        );

        paymentMethod.value = details.paymentMethod;

        final actList = details.activity;
        events.assignAll(
          List.generate(
            actList.length,
            (i) => SubscriptionActivityEvent.fromDto(
              actList[i],
              hasLine: i < actList.length - 1,
            ),
          ),
        );
      } else {
        detailsError.value =
            response.message ?? 'Failed to fetch subscription details.';
      }
    } catch (e) {
      detailsError.value = 'Failed to fetch subscription details: $e';
    } finally {
      isLoadingDetails.value = false;
    }
  }

  SubscriptionItem get resolvedSubscription {
    if (currentSubscription.value != null) {
      return currentSubscription.value!;
    }
    if (Get.isRegistered<SubscriptionsController>()) {
      final parent = Get.find<SubscriptionsController>();
      if (parent.selectedSubscription.value != null) {
        return parent.selectedSubscription.value!;
      }
    }
    return SubscriptionsController.defaultSubscriptions.first;
  }

  // ---------------------------------------------------------------------------
  // Dynamic UI Getters
  // ---------------------------------------------------------------------------
  bool get hasScheduledDowngrade {
    final sub = resolvedSubscription;
    if (sub.subscriptionId != null || hasLoadedDetailsFromApi.value) {
      return sub.pendingPlanId != null;
    }
    return true; // Default test fallback
  }

  String get scheduledDowngradeDescription {
    final sub = resolvedSubscription;
    if (sub.subscriptionId != null && sub.pendingPlanId != null) {
      final target = sub.pendingPlanName ?? 'the scheduled plan';
      return 'This plan will automatically change to $target on ${sub.periodEndFormatted}.';
    }
    return 'This plan will automatically change to Growth on 10.11.2026.';
  }

  String get cleanPrice => resolvedSubscription.cleanPrice;
  String get cadenceUnit => resolvedSubscription.intervalUnit.trim();

  double get periodProgressFactor {
    final sub = resolvedSubscription;
    if (sub.currentPeriodStart == null || sub.currentPeriodEnd == null) {
      return SubscriptionsController.heroProgressFactor;
    }
    final total = sub.currentPeriodEnd!
        .difference(sub.currentPeriodStart!)
        .inHours
        .clamp(1, 87840);
    final elapsed = DateTime.now()
        .toUtc()
        .difference(sub.currentPeriodStart!.toUtc())
        .inHours
        .clamp(0, total);
    return (elapsed / total).clamp(0.0, 1.0);
  }

  String get periodStatsText {
    final sub = resolvedSubscription;
    if (sub.currentPeriodStart == null || sub.currentPeriodEnd == null) {
      return SubscriptionsController.heroPeriodStats;
    }
    final totalDays = sub.currentPeriodEnd!
        .difference(sub.currentPeriodStart!)
        .inDays
        .clamp(1, 3660);
    final elapsedDays = DateTime.now()
        .toUtc()
        .difference(sub.currentPeriodStart!.toUtc())
        .inDays
        .clamp(0, totalDays);
    final remaining = (totalDays - elapsedDays).clamp(0, totalDays);
    return '$elapsedDays days elapsed · $remaining days remaining';
  }

  String get periodStartText => resolvedSubscription.currentPeriodStart != null
      ? resolvedSubscription.periodStartFormatted
      : SubscriptionsController.heroPeriodStart;

  String get periodNextText => resolvedSubscription.currentPeriodEnd != null
      ? resolvedSubscription.periodEndFormatted
      : SubscriptionsController.heroPeriodNext;

  String get customerInitial {
    final customer = resolvedSubscription.customer.trim();
    return customer.isNotEmpty ? customer[0].toUpperCase() : 'N';
  }

  String get customerEmail {
    final email = resolvedSubscription.customerEmail;
    if (email != null && email.trim().isNotEmpty) {
      return email;
    }
    final slug = resolvedSubscription.customer
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '');
    return 'billing@${slug.isEmpty ? 'customer' : slug}.example';
  }

  String get paymentMethodTitle {
    final pm = paymentMethod.value;
    if (pm != null) return pm.label;
    if (hasLoadedDetailsFromApi.value) return 'No payment method on file';
    return 'Card ending 4242';
  }

  String get paymentMethodSubtitle {
    final pm = paymentMethod.value;
    if (pm != null) {
      if (pm.expiry != null && pm.expiry!.trim().isNotEmpty) {
        return 'Expires ${pm.expiry}';
      }
      return '${pm.methodType} · Active';
    }
    if (hasLoadedDetailsFromApi.value) {
      return 'Add or update payment credentials';
    }
    return 'Expires 08/28';
  }

  List<Map<String, String>> get leftMetadataFields {
    final sub = resolvedSubscription;
    final autoRenew = sub.cancelAtPeriodEnd
        ? 'Off'
        : (sub.status == 'Paused'
              ? 'Paused'
              : (sub.status == 'Active' ||
                        sub.status == 'Trialing' ||
                        sub.status == 'Past Due'
                    ? 'On'
                    : 'Off'));
    final customerSince = sub.createdAt != null
        ? SubscriptionsController.formatDate(sub.createdAt)
        : '10.03.2026';

    return [
      {'label': 'Subscription ID', 'value': sub.id},
      {
        'label': 'Billing cadence',
        'value':
            '${sub.cadence} (every 1 ${sub.cadence.toLowerCase() == 'annual' ? 'year' : 'month'})',
      },
      {'label': 'Current cycle', 'value': sub.cycle},
      {'label': 'Auto-renew', 'value': autoRenew},
      {'label': 'Customer since', 'value': customerSince},
    ];
  }

  List<Map<String, String>> get rightMetadataFields {
    final sub = resolvedSubscription;
    final scheduledChange = sub.pendingPlanName != null
        ? '${sub.pendingPlanName} on ${sub.periodEndFormatted}'
        : (sub.subscriptionId != null ? 'None' : 'Growth on 10.11.2026');

    return [
      {'label': 'Plan', 'value': sub.plan},
      {'label': 'Price', 'value': sub.price},
      {'label': 'Next renewal', 'value': periodNextText},
      {'label': 'Scheduled change', 'value': scheduledChange},
    ];
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------
  Future<void> onKeepCurrentPlan() async {
    final sub = resolvedSubscription;
    if (Get.isRegistered<SubscriptionsController>()) {
      await Get.find<SubscriptionsController>().onKeepCurrentPlan(sub);
      if (sub.subscriptionId != null) {
        await fetchDetails(sub.subscriptionId!, silent: true);
      }
    } else {
      CustomSnackbar.showSuccess(
        title: 'Downgrade Cancelled',
        message: 'The scheduled plan downgrade has been cancelled.',
      );
    }
  }

  void onChangePlan() {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onChangePlan();
    } else if (Get.isRegistered<LandingController>()) {
      Get.find<LandingController>().onNavigate(Routes.plans);
    }
  }

  void onViewInvoices() {
    if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().onViewInvoices(resolvedSubscription);
    } else if (Get.isRegistered<LandingController>()) {
      Get.find<LandingController>().navigateToInvoices(
        subscriptionId: resolvedSubscription.subscriptionId,
      );
    }
  }

  void openInvoiceReceipt(
    BuildContext context, {
    SubscriptionInvoiceRecord? record,
  }) {
    final sub = resolvedSubscription;
    final dto = record?.dto ?? (apiInvoices.isNotEmpty ? apiInvoices.first : null);

    if (dto == null && record == null) {
      onViewInvoices();
      return;
    }

    final invoiceNumber = dto?.invoiceNumber ?? record?.id ?? 'INV-${sub.id}';
    final amountStr = dto != null
        ? '${SubscriptionsController.formatRupees(dto.totalAmount / 100.0)}.00'
        : (record?.amount ?? cleanPrice);
    final subtotalStr = dto != null
        ? '${SubscriptionsController.formatRupees(dto.subtotal / 100.0)}.00'
        : amountStr;
    final taxStr = dto != null
        ? '${SubscriptionsController.formatRupees(dto.taxAmount / 100.0)}.00'
        : '₹0.00';
    final dateStr = dto != null
        ? SubscriptionsController.formatDate(dto.paidAt ?? dto.createdAt)
        : (record?.date ?? periodStartText);

    InvoiceViewerWidget.show(
      context: context,
      data: InvoiceViewerData(
        number: invoiceNumber,
        status: (dto?.status ?? record?.status ?? 'PAID').toUpperCase(),
        billedToName: sub.customer,
        billedToEmail: customerEmail,
        issuedDate: dateStr,
        dueDate: dateStr,
        lineItems: [
          CustomLedgerLineItem(
            title: '${sub.plan} Plan (${sub.cadence})',
            subtitle: dto?.billingReason ?? 'Recurring subscription billing',
            amount: subtotalStr,
          ),
        ],
        summaryRows: [
          CustomLedgerSummaryRow(label: 'Subtotal', value: subtotalStr),
          CustomLedgerSummaryRow(label: 'Tax', value: taxStr),
          CustomLedgerSummaryRow(
            label: 'Total',
            value: amountStr,
            isTotal: true,
          ),
        ],
        paidLabel: dto?.paidAt != null
            ? 'Paid on ${SubscriptionsController.formatDate(dto!.paidAt)}'
            : null,
      ),
    );
  }

  Future<void> onCancelSubscriptionForItem(SubscriptionItem item) async {
    if (Get.isRegistered<SubscriptionsController>()) {
      await Get.find<SubscriptionsController>().onCancelSubscriptionForItem(
        item,
      );
      if (item.subscriptionId != null) {
        await fetchDetails(item.subscriptionId!, silent: true);
      }
    } else {
      CustomSnackbar.showFailure(
        title: 'Subscription Cancelled',
        message: 'Subscription ${item.id} has been cancelled.',
      );
    }
  }

  Future<void> onReactivateSubscription(SubscriptionItem item) async {
    if (Get.isRegistered<SubscriptionsController>()) {
      await Get.find<SubscriptionsController>().onReactivateSubscription(item);
      if (item.subscriptionId != null) {
        await fetchDetails(item.subscriptionId!, silent: true);
      }
    }
  }

  void preparePaymentMethodForm() {
    final pm = paymentMethod.value;
    selectedPaymentMethodType.value = pm?.methodType ?? 'CARD';
    pmLabelController.text = pm?.label ?? '';
    pmLast4Controller.text = pm?.last4 ?? '';
    pmExpiryController.text = pm?.expiry ?? '';
  }

  Future<bool> submitPaymentMethodUpdate(SubscriptionItem item) async {
    final label = pmLabelController.text.trim();
    if (label.isEmpty) {
      CustomSnackbar.showWarning(
        title: 'Required Field',
        message: 'Please enter a payment method label (e.g. Visa ending 4242).',
      );
      return false;
    }

    final subId = item.subscriptionId;
    if (subId == null || PrototypeMode.enabled) {
      CustomSnackbar.showSuccess(
        title: 'Payment Method Updated',
        message: subId == null
            ? 'Updated payment credentials for ${item.customer}.'
            : 'Payment method saved (prototype — no API call).',
      );
      return true;
    }

    isSavingPaymentMethod.value = true;
    final response = await _subscriptionService.updatePaymentMethod(
      subscriptionId: subId,
      methodType: selectedPaymentMethodType.value,
      label: label,
      last4: pmLast4Controller.text.trim().isNotEmpty
          ? pmLast4Controller.text.trim()
          : null,
      expiry: pmExpiryController.text.trim().isNotEmpty
          ? pmExpiryController.text.trim()
          : null,
    );
    isSavingPaymentMethod.value = false;

    if (response.success) {
      CustomSnackbar.showSuccess(
        title: 'Payment Method Updated',
        message: response.message ?? 'Payment method saved successfully.',
      );
      await fetchDetails(subId, silent: true);
      return true;
    }
    return false;
  }

  void onViewCustomerProfile(String customer) {
    final openDirectory = Get.isRegistered<GlobalController>() &&
        GlobalController.to.can(AppFeature.customersView);
    if (Get.isRegistered<LandingController>()) {
      Get.find<LandingController>().onNavigate(
        openDirectory ? Routes.customers : Routes.profile,
      );
    } else {
      Get.snackbar(
        'Customer Profile',
        'Navigating to profile for $customer...',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryDark,
        colorText: AppColors.lightSurface,
        margin: const EdgeInsets.all(16),
        borderRadius: AppRadius.input,
      );
    }
  }
}
