import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Invoices Management and Billing Ledger Screen for Subsyra.
///
/// Implements the complete invoice directory, KPI performance cards,
/// filtering, search, pagination, confirmation modals, and invoice detail
/// viewer using centralized widgets from [widgets.dart]:
/// - [CustomPrimaryCard] for KPI metrics and table card container.
/// - [CustomStatusBadge] for color-coded status badges and growth badges.
/// - [CustomSearchBarWidget] for INV number, customer, and email search.
/// - [CustomFilterTabs] for reactive status pills with live counts.
/// - [CustomFilterButton] for billing reason dropdown.
/// - [CustomUserAvatar] for customer initials avatar.
/// - [CustomMoreActionButton] for action popup menus.
/// - [CustomPaginatedNavigationWidget] for table pagination.
/// - [InvoiceViewerWidget] global drawer for viewing invoice details.
/// - [CustomConfirmationModal] for Mark as Paid and Void Invoice confirmations.
/// - [CustomInfoBanner] for notification feedback alerts.
///
/// Adheres strictly to clean_code.mdc:
/// - Reusable component first (Zero duplication rule).
/// - Pure declarative UI extending [GetView<InvoicesController>].
/// - Zero raw hardcoded colors or business calculations in UI.
class InvoicesScreen extends GetView<InvoicesController> {
  const InvoicesScreen({super.key, this.showStandaloneHeader = false});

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
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: isSuccess
                        ? CustomInfoBanner.success(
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

                // Filter Bar: Status Tabs + Search Field in Row
                _buildFilterBar(context, isDesktop: isDesktop),
                const SizedBox(height: 16),

                // Main Table Container Card
                _buildMainCard(context, isDesktop: isDesktop),
              ],
            ),
          ),

          // Global Invoice Viewer Drawer
          Obx(() {
            final inv = controller.selectedInvoice.value;
            if (inv == null) return const SizedBox.shrink();

            return InvoiceViewerWidget(
              invoiceNumber: inv.number,
              status: inv.status,
              statusBackgroundColor: inv.statusBackgroundColor,
              statusForegroundColor: inv.statusForegroundColor,
              statusBorder: inv.statusBorder,
              billedToName: inv.customerName,
              billedToEmail: inv.customerEmail,
              issuedDate: inv.issuedDate,
              dueDate: inv.dueDate,
              metadataDetails: {
                'Billing reason': inv.reasonLabel,
                'Subscription': inv.subscriptionId,
                'Payment': inv.paymentId ?? '—',
                'Paid on':
                    inv.paidOn ?? (inv.status == 'PAID' ? inv.dueDate : '—'),
              },
              lineItems: [
                CustomLedgerLineItem(
                  title: inv.lineTitle,
                  subtitle: inv.plan,
                  amount: inv.subtotalFormatted,
                ),
              ],
              summaryRows: [
                CustomLedgerSummaryRow(
                  label: 'Subtotal',
                  value: inv.subtotalFormatted,
                ),
                CustomLedgerSummaryRow(
                  label: 'GST (18%)',
                  value: inv.taxFormatted,
                ),
                CustomLedgerSummaryRow(
                  label: 'Total',
                  value: inv.totalFormatted,
                  isTotal: true,
                ),
              ],
              paidLabel: inv.paidLabel,
              onClose: controller.closeInvoice,
              onPrint: () => controller.printInvoice(inv),
              onDownloadPdf: () => controller.downloadPdf(inv),
              onMarkAsPaid: inv.canAct
                  ? () => _confirmMarkAsPaid(context, inv)
                  : null,
              onVoidInvoice: inv.canAct
                  ? () => _confirmVoidInvoice(context, inv)
                  : null,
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
              'Invoices',
              style: AppTypography.h2.copyWith(
                fontSize: AppScale.font(isDesktop ? 26 : 22),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Issued invoices, tax receipts & overdue items',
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
            const SizedBox(width: 12),
            CustomPrimaryButton(
              text: isDesktop ? 'Create Manual Invoice' : null,
              iconData: LucideIcons.plus,
              tooltip: isDesktop ? null : 'Create Manual Invoice',
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
              onPressed: controller.createManualInvoice,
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
      final invoiced = controller.formatCurrency0(
        controller.totalInvoicedAmount,
      );
      final paid = controller.formatCurrency0(controller.collectedPaidAmount);
      final open = controller.formatCurrency0(controller.pendingOpenAmount);
      final bad = controller.formatCurrency0(controller.uncollectibleAmount);

      final collectedPct = controller.collectedPercentage;
      final openCount = controller.openCount;
      final badCount = controller.badCount;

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
              // Card 1: Total Invoiced
              CustomKpiCard(
                width: cardWidth,
                title: 'Total Invoiced',
                value: invoiced,
                iconData: LucideIcons.fileText,
                badge: const CustomStatusBadge(
                  label: '↗ 12%',
                  backgroundColor: AppColors.successContainer,
                  textColor: AppColors.successText,
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
              ),

              // Card 2: Collected / Paid
              CustomKpiCard(
                width: cardWidth,
                title: 'Collected / Paid',
                value: paid,
                iconData: LucideIcons.checkCircle2,
                badge: CustomStatusBadge(
                  label: '$collectedPct% collected',
                  backgroundColor: AppColors.successContainer,
                  textColor: AppColors.successText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              ),

              // Card 3: Pending / Open
              CustomKpiCard(
                width: cardWidth,
                title: 'Pending / Open',
                value: open,
                iconData: LucideIcons.clock,
                badge: CustomStatusBadge(
                  label: '$openCount open',
                  backgroundColor: AppColors.warningContainer,
                  textColor: AppColors.warningText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              ),

              // Card 4: Uncollectible / Past Due
              CustomKpiCard(
                width: cardWidth,
                title: 'Uncollectible / Past Due',
                value: bad,
                iconData: LucideIcons.alertTriangle,
                badge: CustomStatusBadge(
                  label: '$badCount uncollectible',
                  backgroundColor: AppColors.dangerContainer,
                  textColor: AppColors.dangerText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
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
      hintText: 'Search INV number, name or email',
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
        final invoices = controller.paginatedInvoices;
        final totalCount = controller.filteredInvoices.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomPaginatedTable(
              minTableWidth: 1040.0,
              columns: const [
                CustomTableColumn(
                  label: 'Invoice #',
                  flex: 16,
                  padding: EdgeInsets.only(left: 8),
                ),
                CustomTableColumn(label: 'Customer', flex: 26),
                CustomTableColumn(label: 'Plan', flex: 14),
                CustomTableColumn(label: 'Date', flex: 14),
                CustomTableColumn(
                  label: 'Amount /',
                  flex: 12,
                  headerAlignment: TextAlign.right,
                ),
                CustomTableColumn(label: ' Status', flex: 13),
                CustomTableColumn(
                  label: 'Actions',
                  fixedWidth: 52,
                  alignment: Alignment.center,
                ),
              ],
              rows: invoices
                  .map((inv) => _buildTableRow(context, inv))
                  .toList(),
              currentPage: controller.currentPage.value,
              totalPages: controller.totalPages,
              emptyState: _buildEmptyState(context),
              showFooter: false,
            ),
            const SizedBox(height: 12),
            _buildTableFooter(context, invoices.length, totalCount),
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
                      ? 'No invoices'
                      : 'Showing $start–$end of $total invoices',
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
                    ? 'No invoices'
                    : 'Showing $start–$end of $total invoices',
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

  Widget _buildTableRow(BuildContext context, InvoiceItem inv) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightBorderSubtle)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          // Invoice # Link
          Expanded(
            flex: 16,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: InkWell(
                onTap: () => controller.openInvoice(inv),
                borderRadius: BorderRadius.circular(4),
                child: Text(
                  inv.number,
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
                  name: inv.customerName,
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
                        inv.customerName,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        inv.customerEmail,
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

          // Plan
          Expanded(
            flex: 14,
            child: Text(
              inv.plan,
              style: AppTypography.r13.copyWith(
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),

          // Date (Issued + Due)
          Expanded(
            flex: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppDateFormat.formatDateFromString(inv.issuedDate),
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  'Due ${AppDateFormat.formatDateFromString(inv.dueDate)}',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),

          // Amount
          Expanded(
            flex: 12,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  inv.totalFormatted,
                  style: AppTypography.r13.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
            ),
          ),

          // Status Badge
          Expanded(
            flex: 13,
            child: Align(
              alignment: Alignment.centerLeft,
              child: CustomStatusBadge(
                label: inv.status,
                backgroundColor: inv.statusBackgroundColor,
                textColor: inv.statusForegroundColor,
                border: inv.statusBorder != null
                    ? Border.fromBorderSide(inv.statusBorder!)
                    : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          // Actions Menu
          SizedBox(
            width: 52,
            child: Center(
              child: CustomMoreActionButton<String>(
                iconSize: 18,
                onSelected: (action) {
                  switch (action) {
                    case 'view':
                      controller.openInvoice(inv);
                      break;
                    case 'download':
                      controller.downloadPdf(inv);
                      break;
                    case 'print':
                      controller.printInvoice(inv);
                      break;
                    case 'resend':
                      controller.resendReceipt(inv);
                      break;
                  }
                },
                items: const [
                  CustomMoreActionItem(
                    value: 'view',
                    iconData: LucideIcons.fileText,
                    label: 'View Invoice',
                  ),
                  CustomMoreActionItem(
                    value: 'download',
                    iconData: LucideIcons.download,
                    label: 'Download PDF',
                  ),
                  CustomMoreActionItem(
                    value: 'print',
                    iconData: LucideIcons.printer,
                    label: 'Print',
                  ),
                  CustomMoreActionItem(
                    value: 'resend',
                    iconData: LucideIcons.mail,
                    label: 'Resend Receipt',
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
              LucideIcons.fileText,
              size: 28,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No invoices found',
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
  // Action Confirmations
  // ---------------------------------------------------------------------------
  Future<void> _confirmMarkAsPaid(BuildContext context, InvoiceItem inv) async {
    final confirmed = await CustomConfirmationModal.show(
      context: context,
      title: 'Mark ${inv.number} as paid?',
      message:
          'Use this when the customer has settled the amount outside the payment gateway. The invoice status changes to Paid.',
      confirmText: 'Mark as Paid',
      cancelText: 'Cancel',
      iconData: LucideIcons.checkCircle2,
    );
    if (confirmed == true) {
      controller.markAsPaid(inv);
    }
  }

  Future<void> _confirmVoidInvoice(
    BuildContext context,
    InvoiceItem inv,
  ) async {
    final confirmed = await CustomConfirmationModal.show(
      context: context,
      title: 'Void ${inv.number}?',
      message:
          'A voided invoice can no longer be paid and can’t be reopened. This is meant for cancelled or incorrect invoices.',
      confirmText: 'Void Invoice',
      cancelText: 'Cancel',
      isDestructive: true,
      iconData: LucideIcons.alertTriangle,
    );
    if (confirmed == true) {
      controller.voidInvoice(inv);
    }
  }
}
