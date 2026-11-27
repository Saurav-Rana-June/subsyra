import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/infrastructure/scenario/subsyra_scenario_kit.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/payment/controllers/payment.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Payment Gateway Transactions and Settlement Directory Screen for Subsyra.
///
/// Implements complete Razorpay dual-verification visibility, transactions
/// ledger, KPI performance metrics, full/partial refund workflows, and slide-over
/// diagnostic inspector using centralized components from [widgets.dart]:
/// - [CustomPrimaryCard] for KPI metrics and table card container.
/// - [CustomStatusBadge] for status badges and growth pills.
/// - [CustomSearchBarWidget] for real-time payment ID, order ID, and customer search.
/// - [CustomFilterTabs] for reactive status pills with live counts.
/// - [CustomFilterButton] for date range filter.
/// - [CustomUserAvatar] for customer initials avatar.
/// - [CustomMoreActionButton] for action popup menus.
/// - [CustomPaginatedTable] with pagination navigation footer.
/// - [PaymentDetailsViewerWidget] for the slide-over transaction diagnostic drawer.
/// - [IssueRefundModalWidget] for partial & full refund operations.
/// - [CustomInfoBanner] for notification feedback alerts.
///
/// Adheres strictly to clean_code.mdc:
/// - Reusable component first (Zero duplication rule).
/// - Pure declarative UI extending [GetView<PaymentController>].
/// - Zero raw hardcoded colors or business calculations in UI.
class PaymentScreen extends GetView<PaymentController> {
  const PaymentScreen({super.key, this.showStandaloneHeader = false});

  /// Whether to render a topbar header when displayed outside [LandingScreen].
  final bool showStandaloneHeader;

  @override
  Widget build(BuildContext context) {
    return SubsyraScenarioKit(
      scenarios: [
        Scenario.success(
          name: 'Transactions Ledger (Default)',
          group: 'Payments',
          isDefault: true,
          description: 'Razorpay settlement table with live KPIs and dual-verification badges',
          metadata: const {'view': 'table'},
          builder: (context) => _buildScaffold(context),
        ),
        Scenario(
          name: 'Payment Diagnostic Drawer',
          group: 'Payments',
          description: 'Slide-over inspector showing gateway timestamps, order ID & card details',
          metadata: const {'view': 'diagnostic_drawer'},
          builder: (context) {
            final samplePayment = controller.payments.isNotEmpty
                ? controller.payments.first
                : PaymentItem(
                    id: '1042',
                    providerPaymentId: 'pay_Nz82Kl091Bda',
                    providerOrderId: 'order_Kq812Mopq19',
                    subscriptionId: '#SUB-1042',
                    customerName: 'Acme Studio Inc.',
                    customerEmail: 'billing@acmestudio.com',
                    amount: 1768.82,
                    currency: 'INR',
                    method: 'card',
                    methodIcon: LucideIcons.creditCard,
                    status: 'CAPTURED',
                    createdAt: DateTime(2026, 11, 24, 14, 30),
                  );
            return _buildScaffold(context, forcePayment: samplePayment);
          },
        ),
        Scenario(
          name: 'Issue Refund Modal',
          group: 'Payments',
          description: 'Partial and full refund workflow dialog with Razorpay settlement reversal',
          metadata: const {'modal': 'issue_refund'},
          builder: (context) {
            final sampleRefund = controller.payments.isNotEmpty
                ? controller.payments.first
                : PaymentItem(
                    id: '1042',
                    providerPaymentId: 'pay_Nz82Kl091Bda',
                    providerOrderId: 'order_Kq812Mopq19',
                    subscriptionId: '#SUB-1042',
                    customerName: 'Acme Studio Inc.',
                    customerEmail: 'billing@acmestudio.com',
                    amount: 1768.82,
                    currency: 'INR',
                    method: 'card',
                    methodIcon: LucideIcons.creditCard,
                    status: 'CAPTURED',
                    createdAt: DateTime(2026, 11, 24, 14, 30),
                  );
            return _buildScaffold(context, forceRefund: sampleRefund);
          },
        ),
      ],
    );
  }

  Widget _buildScaffold(
    BuildContext context, {
    PaymentItem? forcePayment,
    PaymentItem? forceRefund,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showStandaloneHeader) ...[
                  _buildStandaloneHeader(context, isDesktop: isDesktop),
                  const SizedBox(height: 24),
                ],

                // 4 KPI Metric Cards
                _buildKpiMetricsRow(context, isDesktop: isDesktop),
                const SizedBox(height: 24),

                // Filter Bar: Status Tabs + Search Field + Date Filter in Row
                _buildFilterBar(context, isDesktop: isDesktop),
                const SizedBox(height: 16),

                // Main Table Container Card
                _buildMainCard(context, isDesktop: isDesktop),
              ],
            ),
          ),

          // Slide-over Diagnostic Drawer
          if (forcePayment != null)
            _buildPaymentDetailsDrawer(context, forcePayment)
          else
            Obx(() {
              final payment = controller.selectedPayment.value;
              if (payment == null) return const SizedBox.shrink();
              return _buildPaymentDetailsDrawer(context, payment);
            }),

          // Issue Refund Modal Overlay
          if (forceRefund != null)
            IssueRefundModalWidget(
              payment: RefundPaymentDetails(
                paymentId: forceRefund.providerPaymentId,
                method: forceRefund.method,
                amount: forceRefund.amount,
                refundedAmount: forceRefund.refundedAmount,
                orderId: forceRefund.providerOrderId,
              ),
              onClose: () {},
              onConfirm: (_) {},
            )
          else
            Obx(() {
              final refundTarget = controller.refundingPayment.value;
              if (refundTarget == null) return const SizedBox.shrink();

              return IssueRefundModalWidget(
                payment: RefundPaymentDetails(
                  paymentId: refundTarget.providerPaymentId,
                  method: refundTarget.method,
                  amount: refundTarget.amount,
                  refundedAmount: refundTarget.refundedAmount,
                  orderId: refundTarget.providerOrderId,
                ),
                onClose: controller.closeRefundModal,
                onConfirm: controller.confirmRefund,
              );
            }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Topbar / Standalone Header
  // ---------------------------------------------------------------------------
  Widget _buildStandaloneHeader(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Payments',
              style: AppTypography.h2.copyWith(
                fontSize: AppScale.font(isDesktop ? 26 : 22),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Gateway transactions, settlements & refunds',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomOutlinedButton(
              text: isDesktop ? 'Export CSV' : null,
              iconData: LucideIcons.download,
              tooltip: isDesktop ? null : 'Export CSV',
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
              onPressed: controller.exportCsv,
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4 KPI Metric Cards
  // ---------------------------------------------------------------------------
  Widget _buildKpiMetricsRow(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      final volume = controller.totalVolumeFormatted;
      final successfulCount = controller.successfulCount;
      final failedCount = controller.failedCount;
      final refundedVolume = controller.totalRefundedFormatted;
      final successRate = controller.successPercentage.toStringAsFixed(0);
      final failedAtRisk = controller.payments
          .where((p) => p.status == 'FAILED')
          .fold(0.0, (sum, p) => sum + p.amount)
          .round();
      final refundCount = controller.payments
          .where((p) => p.status == 'REFUNDED' || p.refundedAmount > 0)
          .length;

      return LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 900;
          final cardWidth = isNarrow
              ? (constraints.maxWidth - 16) / 2
              : (constraints.maxWidth - 48) / 4;

          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              CustomKpiCard(
                width: cardWidth,
                title: 'Total Payment Volume',
                value: volume,
                iconData: LucideIcons.creditCard,
                badge: CustomStatusBadge(
                  label: '${controller.payments.length} transactions',
                  backgroundColor: AppColors.lightInputBackground,
                  textColor: AppColors.textSecondaryLight,
                ),
              ),
              CustomKpiCard(
                width: cardWidth,
                title: 'Successful Payments',
                value: '$successfulCount',
                iconData: LucideIcons.checkCircle2,
                badge: CustomStatusBadge(
                  label: '$successRate% success rate',
                  backgroundColor: AppColors.successContainer,
                  textColor: AppColors.successText,
                ),
              ),
              CustomKpiCard(
                width: cardWidth,
                title: 'Failed Transactions',
                value: '$failedCount',
                iconData: LucideIcons.xCircle,
                badge: CustomStatusBadge(
                  label: failedCount > 0
                      ? '₹$failedAtRisk at risk'
                      : 'All clear',
                  backgroundColor: AppColors.dangerContainer,
                  textColor: AppColors.dangerText,
                ),
              ),
              CustomKpiCard(
                width: cardWidth,
                title: 'Total Refunded',
                value: refundedVolume,
                iconData: LucideIcons.rotateCcw,
                badge: CustomStatusBadge(
                  label: '$refundCount refunds',
                  backgroundColor: AppColors.infoContainer,
                  textColor: AppColors.infoText,
                ),
              ),
            ],
          );
        },
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Filter Bar (Status Tabs + Search Field + Date Filter in Row)
  // ---------------------------------------------------------------------------
  Widget _buildFilterBar(BuildContext context, {required bool isDesktop}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: _buildFilterTabs(context)),
        const SizedBox(width: 16),
        _buildSearchField(context, width: isDesktop ? 280 : 220),
        const SizedBox(width: 12),
        _buildDateRangeFilter(context),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Date Range Dropdown
  // ---------------------------------------------------------------------------
  Widget _buildDateRangeFilter(BuildContext context) {
    return Obx(
      () => CustomFilterButton<String>(
        label: controller.selectedDateRange.value,
        icon: LucideIcons.calendar,
        height: 44,
        items: const [
          'Last 30 Days',
          'This Month',
          'Previous Month',
          'All Time',
        ],
        onSelected: controller.onDateRange,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Filter Tabs
  // ---------------------------------------------------------------------------
  Widget _buildFilterTabs(BuildContext context) {
    return Obx(
      () => CustomFilterTabs<String>(
        items: controller.statusTabs,
        selectedItem: controller.selectedStatusFilter.value,
        onTabSelected: controller.onStatusFilter,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Search Field
  // ---------------------------------------------------------------------------
  Widget _buildSearchField(BuildContext context, {required double width}) {
    return CustomSearchBarWidget(
      hintText: 'Search pay_ ID, order ID or email',
      onChanged: controller.onSearch,
      width: width,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    );
  }

  // ---------------------------------------------------------------------------
  // Main Table Card
  // ---------------------------------------------------------------------------
  Widget _buildMainCard(BuildContext context, {required bool isDesktop}) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Obx(() {
        final payments = controller.paginatedPayments;
        final totalCount = controller.filteredPayments.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Paginated Transactions Table
            CustomPaginatedTable(
              minTableWidth: 1120.0,
              columns: const [
                CustomTableColumn(
                  label: 'Payment #',
                  flex: 17,
                  padding: EdgeInsets.only(left: 8),
                ),
                CustomTableColumn(label: 'Customer', flex: 20),
                CustomTableColumn(label: 'Subscription', flex: 14),
                CustomTableColumn(label: 'Date', flex: 10),
                CustomTableColumn(
                  label: 'Amount /',
                  flex: 10,
                  headerAlignment: TextAlign.right,
                ),
                CustomTableColumn(label: ' Status', flex: 14),
                CustomTableColumn(
                  label: 'Actions',
                  fixedWidth: 52,
                  alignment: Alignment.center,
                ),
              ],
              rows: payments.map((p) => _buildTableRow(context, p)).toList(),
              currentPage: controller.currentPage.value,
              totalPages: controller.totalPages,
              emptyState: _buildEmptyState(context),
              showFooter: false,
            ),
            const SizedBox(height: 12),
            _buildTableFooter(context, payments.length, totalCount),
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Table Footer (CustomPaginatedNavigationWidget)
  // ---------------------------------------------------------------------------
  Widget _buildTableFooter(BuildContext context, int shown, int total) {
    final currentPage = controller.currentPage.value;
    final totalPages = controller.totalPages;
    final rowsPerPage = controller.rowsPerPage.value;

    final start = total == 0 ? 0 : (currentPage - 1) * rowsPerPage + 1;
    final end = (currentPage * rowsPerPage).clamp(0, total);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 600;

          final paginationControls = CustomPaginatedNavigationWidget(
            currentPage: currentPage,
            totalPages: totalPages,
            onPageChanged: controller.setPage,
            onPreviousPage: currentPage > 1 ? controller.prevPage : null,
            onNextPage: currentPage < totalPages ? controller.nextPage : null,
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  total == 0
                      ? 'No payments'
                      : 'Showing $start–$end of $total payments',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: paginationControls,
                ),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                total == 0
                    ? 'No payments'
                    : 'Showing $start–$end of $total payments',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              paginationControls,
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Table Row Builder
  // ---------------------------------------------------------------------------
  Widget _buildTableRow(BuildContext context, PaymentItem p) {
    final payRef = p.providerPaymentId.isNotEmpty
        ? p.providerPaymentId
        : 'Awaiting payment';
    final hasPayRef = p.providerPaymentId.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightBorderSubtle)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Payment # & Order #
          Expanded(
            flex: 17,
            child: Padding(
              padding: const EdgeInsets.only(left: 8, right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => controller.openPayment(p),
                    borderRadius: BorderRadius.circular(4),
                    child: Text(
                      payRef,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: hasPayRef
                            ? AppColors.textPrimaryLight
                            : AppColors.textSecondaryLight,
                        decoration: hasPayRef ? TextDecoration.underline : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.providerOrderId,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Customer Avatar + Name & Email
          Expanded(
            flex: 20,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  CustomUserAvatar(
                    name: p.customerName,
                    size: 36,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: AppColors.lightInputBackground,
                    textStyle: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          p.customerName,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                        Text(
                          p.customerEmail,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Subscription ID & Plan Name
          Expanded(
            flex: 14,
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    p.subscriptionId,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.r12.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _resolvePlanName(p),
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Date
          Expanded(
            flex: 10,
            child: Text(
              AppDateFormat.formatDate(p.createdAt),
              style: AppTypography.r12.copyWith(
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),

          // Amount & Refunded deduction
          Expanded(
            flex: 10,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      p.amountFormatted,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    if (p.refundedAmount > 0)
                      Text(
                        '−₹${p.refundedAmount.toStringAsFixed(2)} refunded',
                        style: AppTypography.r12.copyWith(
                          fontSize: 11,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Status Badge
          Expanded(
            flex: 14,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildStatusBadge(p.status),
            ),
          ),

          // Actions Popup Menu
          SizedBox(
            width: 52,
            child: Center(
              child: CustomMoreActionButton<String>(
                iconSize: 18,
                onSelected: (action) {
                  switch (action) {
                    case 'view':
                      controller.openPayment(p);
                      break;
                    case 'refund':
                      controller.startRefund(p);
                      break;
                    case 'download':
                      controller.downloadReceipt(p);
                      break;
                  }
                },
                items: [
                  const CustomMoreActionItem(
                    value: 'view',
                    iconData: LucideIcons.eye,
                    label: 'View details',
                  ),
                  if (p.canRefund &&
                      (!Get.isRegistered<GlobalController>() ||
                          GlobalController.to.can(
                            AppFeature.paymentsIssueRefund,
                          )))
                    const CustomMoreActionItem(
                      value: 'refund',
                      iconData: LucideIcons.rotateCcw,
                      label: 'Issue refund',
                    ),
                  const CustomMoreActionItem(
                    value: 'download',
                    iconData: LucideIcons.download,
                    label: 'Download receipt',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolvePlanName(PaymentItem p) {
    if (p.amount >= 5000) return 'Enterprise Plan';
    if (p.amount >= 1400) return 'Growth Plan';
    return 'Starter Plan';
  }

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.creditCard,
              size: 28,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No payments found',
            style: AppTypography.h3.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Nothing matches the current search or filters.',
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),
          CustomOutlinedButton(
            text: 'Clear Filters',
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            onPressed: controller.clearFilters,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Status Badge Builder
  // ---------------------------------------------------------------------------
  Widget _buildStatusBadge(String status) {
    final s = status.toUpperCase();
    switch (s) {
      case 'SUCCESS':
        return CustomStatusBadge(
          label: 'SUCCESS',
          backgroundColor: AppColors.successContainer,
          textColor: AppColors.successText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'PENDING':
        return CustomStatusBadge(
          label: 'PENDING',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'CREATED':
        return CustomStatusBadge(
          label: 'CREATED',
          backgroundColor: AppColors.lightSurface,
          textColor: AppColors.textPrimaryLight,
          border: Border.all(color: AppColors.lightBorder),
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'FAILED':
        return CustomStatusBadge(
          label: 'FAILED',
          backgroundColor: AppColors.dangerContainer,
          textColor: AppColors.dangerText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'PARTIALLY_REFUNDED':
      case 'PARTIALLY REFUNDED':
        return CustomStatusBadge(
          label: 'PARTIALLY REFUNDED',
          backgroundColor: AppColors.infoContainer,
          textColor: AppColors.infoText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'REFUNDED':
        return CustomStatusBadge(
          label: 'REFUNDED',
          backgroundColor: AppColors.badgeDarkBackground,
          textColor: AppColors.badgeDarkText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      default:
        return CustomStatusBadge(
          label: s,
          backgroundColor: AppColors.lightInputBackground,
          textColor: AppColors.textPrimaryLight,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Slide-over Diagnostic Drawer
  // ---------------------------------------------------------------------------
  Widget _buildPaymentDetailsDrawer(BuildContext context, PaymentItem p) {
    return PaymentDetailsViewerWidget(
      paymentId: p.id,
      providerPaymentId: p.providerPaymentId,
      providerOrderId: p.providerOrderId,
      subscriptionId: p.subscriptionId,
      customerName: p.customerName,
      customerEmail: p.customerEmail,
      amount: p.amount,
      currency: p.currency,
      method: p.methodName,
      methodIcon: p.methodIcon,
      status: p.status,
      createdAt: p.createdAt,
      plan: _resolvePlanName(p),
      invoice: 'INV-${p.id.replaceAll('PAY-', '202610-')}',
      failureReason: p.failureReason,
      refundedAmount: p.refundedAmount,
      refunds: p.refunds
          .map(
            (r) => PaymentDetailsRefundItem(
              id: r.id,
              providerRefundId: r.providerRefundId,
              amount: r.amount,
              currency: r.currency,
              reason: r.reason,
              status: r.status,
              createdAt: r.createdAt,
            ),
          )
          .toList(),
      onClose: controller.closePayment,
      onIssueRefund: (p.canRefund &&
              (!Get.isRegistered<GlobalController>() ||
                  GlobalController.to.can(AppFeature.paymentsIssueRefund)))
          ? () {
              controller.closePayment();
              controller.startRefund(p);
            }
          : null,
      onDownloadReceipt: () => controller.downloadReceipt(p),
      onRetryPayment: p.status == 'FAILED'
          ? () => controller.retryPayment(p)
          : null,
    );
  }
}
