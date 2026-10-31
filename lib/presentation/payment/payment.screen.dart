import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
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
/// - [CustomPaginatedTable] with [CustomPaginatedNavigationWidget] footer.
/// - [CustomDrawerWidget] for the slide-over transaction diagnostic drawer.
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

                // Feedback Notice Banner
                Obx(() {
                  final notice = controller.noticeMessage.value;
                  if (notice.isEmpty) return const SizedBox.shrink();

                  final isSuccess = controller.noticeTone.value == 'success';
                  final isError = controller.noticeTone.value == 'error';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: isSuccess
                        ? CustomInfoBanner.success(
                            title: notice,
                            onClose: controller.dismissNotice,
                          )
                        : isError
                        ? CustomInfoBanner.danger(
                            title: notice,
                            onClose: controller.dismissNotice,
                          )
                        : CustomInfoBanner.info(
                            title: notice,
                            onClose: controller.dismissNotice,
                          ),
                  );
                }),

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
          Obx(() {
            final payment = controller.selectedPayment.value;
            if (payment == null) return const SizedBox.shrink();
            return _buildPaymentDetailsDrawer(context, payment);
          }),

          // Issue Refund Modal Overlay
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
              'Audit payment gateway transactions, settlements & refunds',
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
      final successRate = controller.successPercentage.toStringAsFixed(1);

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
                title: 'Total Volume',
                value: volume,
                iconData: LucideIcons.creditCard,
                badge: CustomStatusBadge.success(
                  label: '$successfulCount settled',
                ),
              ),
              CustomKpiCard(
                width: cardWidth,
                title: 'Successful Payments',
                value: '$successfulCount',
                iconData: LucideIcons.checkCircle2,
                badge: CustomStatusBadge.success(label: '$successRate% rate'),
              ),
              CustomKpiCard(
                width: cardWidth,
                title: 'Failed Transactions',
                value: '$failedCount',
                iconData: LucideIcons.alertTriangle,
                badge: failedCount > 0
                    ? CustomStatusBadge.danger(label: '$failedCount failed')
                    : const CustomStatusBadge(
                        label: 'All clear',
                        backgroundColor: AppColors.lightInputBackground,
                        textColor: AppColors.textSecondaryLight,
                      ),
              ),
              CustomKpiCard(
                width: cardWidth,
                title: 'Total Refunded',
                value: refundedVolume,
                iconData: LucideIcons.rotateCcw,
                badge: CustomStatusBadge.info(
                  label: controller.totalRefunded > 0
                      ? 'Audited'
                      : 'No refunds',
                ),
              ),
            ],
          );
        },
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Filter Bar (Status Tabs + Search Field + Date Filter)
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

  Widget _buildFilterTabs(BuildContext context) {
    return Obx(
      () => CustomFilterTabs<String>(
        items: controller.statusTabs,
        selectedItem: controller.selectedStatusFilter.value,
        onTabSelected: controller.onStatusFilter,
      ),
    );
  }

  Widget _buildSearchField(BuildContext context, {required double width}) {
    return CustomSearchBarWidget(
      hintText: 'Search payment ID, order or customer',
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
            CustomPaginatedTable(
              minTableWidth: 1040.0,
              columns: const [
                CustomTableColumn(
                  label: 'Payment #',
                  flex: 16,
                  padding: EdgeInsets.only(left: 8),
                ),
                CustomTableColumn(label: 'Customer', flex: 26),
                CustomTableColumn(label: 'Method', flex: 16),
                CustomTableColumn(label: 'Date', flex: 14),
                CustomTableColumn(
                  label: 'Amount /',
                  flex: 12,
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

  Widget _buildTableRow(BuildContext context, PaymentItem p) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightBorderSubtle)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Payment # Link
          Expanded(
            flex: 16,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: InkWell(
                onTap: () => controller.openPayment(p),
                borderRadius: BorderRadius.circular(4),
                child: Text(
                  p.id,
                  style: AppTypography.r13.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ),
          ),

          // Customer Avatar + Name & Email
          Expanded(
            flex: 26,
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

          // Payment Method (Icon + Label)
          Expanded(
            flex: 16,
            child: Row(
              children: [
                Icon(
                  p.methodIcon,
                  size: 15,
                  color: AppColors.textSecondaryLight,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    p.method,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Date
          Expanded(
            flex: 14,
            child: Text(
              p.dateFormatted,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),

          // Amount
          Expanded(
            flex: 12,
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
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    if (p.refundedAmount > 0)
                      Text(
                        'Ref: ${p.refundedFormatted}',
                        style: AppTypography.r12.copyWith(
                          fontSize: 11,
                          color: AppColors.infoText,
                          fontWeight: FontWeight.w500,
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
                    case 'retry':
                      controller.retryPayment(p);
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
                  if (p.canRefund)
                    const CustomMoreActionItem(
                      value: 'refund',
                      iconData: LucideIcons.rotateCcw,
                      label: 'Issue refund',
                    ),
                  if (p.status == 'FAILED')
                    const CustomMoreActionItem(
                      value: 'retry',
                      iconData: LucideIcons.refreshCw,
                      label: 'Retry payment',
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
    switch (status.toUpperCase()) {
      case 'SUCCESS':
        return const CustomStatusBadge.success(label: 'Success');
      case 'PENDING':
        return const CustomStatusBadge.warning(label: 'Pending');
      case 'FAILED':
        return const CustomStatusBadge.danger(label: 'Failed');
      case 'REFUNDED':
        return const CustomStatusBadge.info(label: 'Refunded');
      case 'PARTIALLY_REFUNDED':
        return const CustomStatusBadge(
          label: 'Partially Refunded',
          backgroundColor: AppColors.infoContainer,
          textColor: AppColors.infoText,
        );
      default:
        return CustomStatusBadge.fromStatus(status);
    }
  }

  // ---------------------------------------------------------------------------
  // Slide-over Diagnostic Drawer
  // ---------------------------------------------------------------------------
  Widget _buildPaymentDetailsDrawer(BuildContext context, PaymentItem p) {
    return CustomDrawerWidget(
      width: 500.0,
      onClose: controller.closePayment,
      title: p.id,
      subtitle: 'Transaction Diagnostic & Ledger Details',
      headerTrailing: _buildStatusBadge(p.status),
      isScrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Amount & Settlement Banner Card
          CustomPrimaryCard(
            padding: const EdgeInsets.all(16),
            backgroundColor: AppColors.lightInputBackground,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL PAID AMOUNT',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.amountFormatted,
                      style: AppTypography.h2.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'GATEWAY',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.shieldCheck,
                          size: 14,
                          color: AppColors.info,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'RAZORPAY',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Failure Alert Banner (if failed)
          if (p.failureReason != null) ...[
            CustomInfoBanner.danger(
              title: 'Transaction Declined by Gateway',
              description: p.failureReason,
            ),
            const SizedBox(height: 20),
          ],

          // Gateway References Section
          _buildDrawerSectionHeader('GATEWAY IDENTIFIERS'),
          const SizedBox(height: 10),
          _buildDrawerKeyVal('Provider Payment ID', p.providerPaymentId),
          _buildDrawerKeyVal('Provider Order ID', p.providerOrderId),
          _buildDrawerKeyVal('Subscription Reference', p.subscriptionId),
          _buildDrawerKeyVal('Payment Method', p.method),
          _buildDrawerKeyVal('Timestamp', p.dateFormatted),
          const SizedBox(height: 20),

          // Customer Profile Section
          _buildDrawerSectionHeader('CUSTOMER DETAILS'),
          const SizedBox(height: 10),
          _buildDrawerKeyVal('Customer Name', p.customerName),
          _buildDrawerKeyVal('Customer Email', p.customerEmail),
          _buildDrawerKeyVal('Billing Currency', p.currency),
          const SizedBox(height: 20),

          // Refund Ledger (if any)
          if (p.refunds.isNotEmpty) ...[
            _buildDrawerSectionHeader('REFUND AUDIT HISTORY'),
            const SizedBox(height: 10),
            for (final rfnd in p.refunds)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CustomPrimaryCard(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            rfnd.providerRefundId,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          CustomStatusBadge.info(
                            label: '-${rfnd.amountFormatted}',
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rfnd.reason,
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ],
      ),
      footer: Row(
        children: [
          if (p.canRefund) ...[
            Expanded(
              child: CustomPrimaryButton(
                text: 'Issue Refund',
                iconData: LucideIcons.rotateCcw,
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                onPressed: () {
                  controller.closePayment();
                  controller.startRefund(p);
                },
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: CustomOutlinedButton(
              text: 'Download Receipt',
              iconData: LucideIcons.download,
              onPressed: () => controller.downloadReceipt(p),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSectionHeader(String title) {
    return Text(
      title,
      style: AppTypography.r12.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: AppColors.textSecondaryLight,
      ),
    );
  }

  Widget _buildDrawerKeyVal(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            key,
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
