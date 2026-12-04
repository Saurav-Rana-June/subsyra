import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/infrastructure/scenario/subsyra_scenario_kit.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Invoices Management and Billing Ledger Screen for Subsyra.
///
/// Implements the complete invoice directory, live KPI performance cards,
/// filtering, search, pagination, manual invoice creation, confirmation modals,
/// and invoice detail viewer using centralized widgets from [widgets.dart].
class InvoicesScreen extends GetView<InvoicesController> {
  const InvoicesScreen({super.key, this.showStandaloneHeader = false});

  /// Whether to render a topbar header when displayed outside [LandingScreen].
  final bool showStandaloneHeader;

  bool get _isAdmin =>
      !Get.isRegistered<GlobalController>() ||
      GlobalController.to.can(AppFeature.invoicesMarkPaid);

  @override
  Widget build(BuildContext context) {
    return SubsyraScenarioKit(
      scenarios: [
        Scenario.success(
          name: 'Invoices Ledger (Default)',
          group: 'Invoices',
          isDefault: true,
          description: 'Live invoice directory with KPI cards, status filters, and table actions',
          metadata: const {'view': 'table'},
          builder: (context) => _buildScaffold(context),
        ),
        Scenario(
          name: 'Manual Invoice Modal',
          group: 'Invoices',
          description: 'Create manual billing invoice dialog for custom customer charges',
          metadata: const {'modal': 'create_manual'},
          builder: (context) => _buildScaffold(context, forceCreateModal: true),
        ),
        Scenario(
          name: 'Invoice Details Viewer',
          group: 'Invoices',
          description: 'Full invoice tax breakdown, line items, and receipt viewer modal',
          metadata: const {'modal': 'invoice_viewer'},
          builder: (context) {
            final sampleInvoice = controller.invoicesList.isNotEmpty
                ? controller.invoicesList.first
                : const InvoiceItem(
                    id: 'INV-1042',
                    number: 'INV-2026-0042',
                    customerName: 'Acme Studio Inc.',
                    customerEmail: 'billing@acmestudio.com',
                    plan: 'Growth Plan',
                    reasonKey: 'RENEWAL',
                    issuedDate: '24.10.2026',
                    dueDate: '24.11.2026',
                    subtotal: 1768.82,
                    status: 'PAID',
                    subscriptionId: '#SUB-1042',
                  );
            return _buildScaffold(context, forceInvoice: sampleInvoice);
          },
        ),
        Scenario.loading(
          name: 'Invoices Loading Skeleton',
          group: 'Invoices',
          description: 'KPI skeleton and table shimmer loaders during synchronization',
          metadata: const {'isLoading': true},
          builder: (context) => _buildScaffold(context, forceLoading: true),
        ),
      ],
    );
  }

  Widget _buildScaffold(
    BuildContext context, {
    bool forceLoading = false,
    bool forceCreateModal = false,
    InvoiceItem? forceInvoice,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    if (forceLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SingleChildScrollView(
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
              CustomKpiCardLoader.section(isDesktop: isDesktop, count: 4),
              const SizedBox(height: 24),
              const CustomListLoaderWidget.table(
                showLeadingAvatar: true,
                rowCount: 6,
                columnFlexes: [16, 24, 13, 13, 13, 11, 12, 6],
                subtitleColumnIndices: {1, 3},
                badgeColumnIndex: 6,
                actionColumnIndex: 7,
                minTableWidth: 1080.0,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          Obx(() {
            if (controller.isLoading.value &&
                !controller.hasLoadedFromApi.value) {
              return SingleChildScrollView(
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
                    CustomKpiCardLoader.section(isDesktop: isDesktop, count: 4),
                    const SizedBox(height: 24),
                    const CustomListLoaderWidget.table(
                      showLeadingAvatar: true,
                      rowCount: 6,
                      columnFlexes: [16, 24, 13, 13, 13, 11, 12, 6],
                      subtitleColumnIndices: {1, 3},
                      badgeColumnIndex: 6,
                      actionColumnIndex: 7,
                      minTableWidth: 1080.0,
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => controller.fetchInvoicesData(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 32 : 16,
                  vertical: isDesktop ? 24 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (controller.isProcessingAction.value) ...[
                      const LinearProgressIndicator(minHeight: 2),
                      const SizedBox(height: 12),
                    ],

                    if (showStandaloneHeader) ...[
                      _buildStandaloneHeader(context, isDesktop: isDesktop),
                      const SizedBox(height: 24),
                    ],

                    if (controller.errorMessage.value != null &&
                        controller.invoicesList.isEmpty) ...[
                      _buildErrorBanner(context),
                      const SizedBox(height: 20),
                    ],

                    if (controller.filterSubscriptionId.value != null) ...[
                      _buildSubscriptionScopeBanner(context),
                      const SizedBox(height: 16),
                    ],

                    // 4 KPI Metric Cards
                    _buildKpiMetricsRow(context, isDesktop: isDesktop),
                    const SizedBox(height: 24),

                    // Filter Bar: Status Tabs + Reason + Search + Date Filter
                    _buildFilterBar(context, isDesktop: isDesktop),
                    const SizedBox(height: 16),

                    // Main Table Container Card
                    _buildMainCard(context, isDesktop: isDesktop),
                  ],
                ),
              ),
            );
          }),

          // Global Invoice Viewer Drawer
          if (forceInvoice != null)
            InvoiceViewerWidget(
              invoiceNumber: forceInvoice.number,
              status: forceInvoice.status,
              statusBackgroundColor: forceInvoice.statusBackgroundColor,
              statusForegroundColor: forceInvoice.statusForegroundColor,
              statusBorder: forceInvoice.statusBorder,
              billedToName: forceInvoice.customerName,
              billedToEmail: forceInvoice.customerEmail,
              issuedDate: forceInvoice.issuedDate,
              dueDate: forceInvoice.dueDate,
              metadataDetails: {
                'Billing reason': forceInvoice.reasonLabel,
                'Subscription': forceInvoice.subscriptionId,
                'Payment': forceInvoice.paymentId ?? '—',
                'Paid on':
                    forceInvoice.paidOn ?? (forceInvoice.status == 'PAID' ? forceInvoice.dueDate : '—'),
              },
              lineItems: [
                CustomLedgerLineItem(
                  title: forceInvoice.lineTitle,
                  subtitle: forceInvoice.plan,
                  amount: forceInvoice.subtotalFormatted,
                ),
              ],
              summaryRows: [
                CustomLedgerSummaryRow(
                  label: 'Subtotal',
                  value: forceInvoice.subtotalFormatted,
                ),
                CustomLedgerSummaryRow(
                  label: forceInvoice.explicitTax != null ? 'Tax / GST' : 'GST (18%)',
                  value: forceInvoice.taxFormatted,
                ),
                CustomLedgerSummaryRow(
                  label: 'Total',
                  value: forceInvoice.totalFormatted,
                  isTotal: true,
                ),
              ],
              paidLabel: forceInvoice.paidLabel,
              onClose: () {},
            )
          else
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
                  label: inv.explicitTax != null ? 'Tax / GST' : 'GST (18%)',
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
              onMarkAsPaid: (_isAdmin && inv.canAct)
                  ? () => _confirmMarkAsPaid(context, inv)
                  : null,
              onVoidInvoice: (_isAdmin && inv.canAct)
                  ? () => _confirmVoidInvoice(context, inv)
                  : null,
            );
          }),

          // Manual Invoice Creation Modal (Admin)
          if (forceCreateModal)
            _buildCreateManualInvoiceModal(context)
          else
            Obx(() {
            if (!controller.isCreateModalRequested.value) {
              return const SizedBox.shrink();
            }
            return _buildCreateManualInvoiceModal(context);
          }),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context) {
    return CustomInfoBanner.danger(
      title: 'Failed to sync invoices',
      description: controller.errorMessage.value ?? '',
      action: CustomOutlinedButton(
        text: 'Retry',
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        onPressed: () => controller.fetchInvoicesData(),
      ),
    );
  }

  Widget _buildSubscriptionScopeBanner(BuildContext context) {
    final subId = controller.filterSubscriptionId.value;
    return CustomInfoBanner.info(
      title: 'Filtered by subscription',
      description:
          'Showing invoices for subscription #$subId. Clear to see all billing history.',
      action: CustomOutlinedButton(
        text: 'Show all',
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        onPressed: controller.clearSubscriptionFilter,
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
            if (_isAdmin) ...[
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
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4 KPI Metric Cards
  // ---------------------------------------------------------------------------
  Widget _buildKpiMetricsRow(BuildContext context, {required bool isDesktop}) {
    final invoiced = controller.formatCurrency0(controller.totalInvoicedAmount);
    final paid = controller.formatCurrency0(controller.collectedPaidAmount);
    final open = controller.formatCurrency0(controller.pendingOpenAmount);
    final bad = controller.formatCurrency0(controller.uncollectibleAmount);

    final collectedPct = controller.collectedPercentage;
    final openCount = controller.openCount;
    final badCount = controller.badCount;
    final positiveGrowth = controller.isPositiveGrowth;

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
              title: 'Total Invoiced',
              value: invoiced,
              iconData: LucideIcons.fileText,
              badge: CustomStatusBadge(
                label: controller.growthBadgeLabel,
                backgroundColor: positiveGrowth
                    ? AppColors.successContainer
                    : AppColors.dangerContainer,
                textColor: positiveGrowth
                    ? AppColors.successText
                    : AppColors.dangerText,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
            ),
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
  }

  // ---------------------------------------------------------------------------
  // Filter Bar (Status Tabs + Reason + Search + Date Filter)
  // ---------------------------------------------------------------------------
  Widget _buildFilterBar(BuildContext context, {required bool isDesktop}) {
    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilterTabs(context),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildSearchField(context, width: 240),
              _buildReasonFilter(context),
              _buildDateRangeFilter(context),
            ],
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: _buildFilterTabs(context)),
        const SizedBox(width: 16),
        _buildSearchField(context, width: 250),
        const SizedBox(width: 12),
        _buildReasonFilter(context),
        const SizedBox(width: 12),
        _buildDateRangeFilter(context),
      ],
    );
  }

  Widget _buildReasonFilter(BuildContext context) {
    return CustomFilterButton<String>(
      label: controller.selectedReasonFilter.value == 'All'
          ? 'All Reasons'
          : controller.selectedReasonFilter.value,
      height: 44,
      spacing: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      items: const [
        'All',
        'Subscription Create',
        'Renewal',
        'Upgrade Proration',
        'Manual Invoice',
      ],
      onSelected: controller.onReasonFilter,
    );
  }

  Widget _buildDateRangeFilter(BuildContext context) {
    return CustomFilterButton<String>(
      value: controller.selectedDateRange.value,
      height: 44,
      spacing: 16,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      items: const ['Last 30 Days', 'This Month', 'Previous Month', 'All Time'],
      onSelected: controller.onDateRange,
    );
  }

  Widget _buildFilterTabs(BuildContext context) {
    return CustomFilterTabs<String>(
      items: controller.statusTabs,
      selectedItem: controller.selectedStatusFilter.value,
      onTabSelected: controller.onStatusFilter,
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
    final invoices = controller.paginatedInvoices;
    final totalCount = controller.filteredInvoices.length;

    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomPaginatedTable(
            minTableWidth: 1080.0,
            columns: const [
              CustomTableColumn(
                label: 'Invoice #',
                flex: 16,
                padding: EdgeInsets.only(left: 8),
              ),
              CustomTableColumn(label: 'Customer', flex: 24),
              CustomTableColumn(label: 'Plan', flex: 13),
              CustomTableColumn(label: 'Reason', flex: 13),
              CustomTableColumn(label: 'Date', flex: 13),
              CustomTableColumn(
                label: 'Amount',
                flex: 11,
                headerAlignment: TextAlign.right,
              ),
              CustomTableColumn(label: 'Status', flex: 12),
              CustomTableColumn(
                label: 'Actions',
                fixedWidth: 52,
                alignment: Alignment.center,
              ),
            ],
            rows: invoices.map((inv) => _buildTableRow(context, inv)).toList(),
            currentPage: controller.currentPage.value,
            totalPages: controller.totalPages,
            emptyState: _buildEmptyState(context),
            showFooter: false,
          ),
          const SizedBox(height: 12),
          _buildTableFooter(context, invoices.length, totalCount),
        ],
      ),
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

          final summaryText = Text(
            total == 0
                ? 'No invoices'
                : 'Showing $start–$end of $total invoices',
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                summaryText,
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
            children: [summaryText, paginationControls],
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
            flex: 24,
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
            flex: 13,
            child: Text(
              inv.plan,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.r13.copyWith(
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),

          // Reason
          Expanded(
            flex: 13,
            child: Text(
              inv.reasonLabel,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),

          // Date (Issued + Due)
          Expanded(
            flex: 13,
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
            flex: 11,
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
            flex: 12,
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
                    case 'mark_paid':
                      _confirmMarkAsPaid(context, inv);
                      break;
                    case 'void':
                      _confirmVoidInvoice(context, inv);
                      break;
                  }
                },
                items: [
                  const CustomMoreActionItem(
                    value: 'view',
                    iconData: LucideIcons.fileText,
                    label: 'View Invoice',
                  ),
                  const CustomMoreActionItem(
                    value: 'download',
                    iconData: LucideIcons.download,
                    label: 'Download receipt',
                  ),
                  const CustomMoreActionItem(
                    value: 'print',
                    iconData: LucideIcons.printer,
                    label: 'Print',
                  ),
                  const CustomMoreActionItem(
                    value: 'resend',
                    iconData: LucideIcons.mail,
                    label: 'Resend Receipt',
                  ),
                  if (_isAdmin && inv.canAct) ...[
                    const CustomMoreActionItem.divider(),
                    const CustomMoreActionItem(
                      value: 'mark_paid',
                      iconData: LucideIcons.checkCircle2,
                      label: 'Mark as Paid',
                    ),
                    const CustomMoreActionItem(
                      value: 'void',
                      iconData: LucideIcons.xCircle,
                      label: 'Void Invoice',
                      isDestructive: true,
                    ),
                  ],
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
  // Create Manual Invoice Modal
  // ---------------------------------------------------------------------------
  Widget _buildCreateManualInvoiceModal(BuildContext context) {
    return CustomModalWidget(
      onClose: () => controller.isCreateModalRequested.value = false,
      title: 'Create Manual Invoice',
      subtitle: 'Issue an off-cycle or custom invoice for a subscriber.',
      headerLeading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        alignment: Alignment.center,
        child: const Icon(LucideIcons.filePlus, size: 18),
      ),
      footer: Wrap(
        alignment: WrapAlignment.end,
        spacing: 12,
        runSpacing: 10,
        children: [
          CustomOutlinedButton(
            text: 'Cancel',
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            onPressed: () => controller.isCreateModalRequested.value = false,
          ),
          CustomPrimaryButton(
            text: 'Create Invoice',
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            isLoading: controller.isSubmittingManualInvoice.value,
            onPressed: controller.submitManualInvoice,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: controller.manualUserIdController,
                  label: 'Customer ID',
                  hintText: 'e.g. 4',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  controller: controller.manualSubIdController,
                  label: 'Subscription ID',
                  hintText: 'e.g. 10',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: controller.manualSubtotalController,
                  label: 'Subtotal (INR)',
                  hintText: 'e.g. 4999',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  controller: controller.manualTaxController,
                  label: 'Tax / GST (INR)',
                  hintText: '0',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Initial Status',
            style: AppTypography.r12.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['OPEN', 'DRAFT', 'PAID'].map((st) {
              final selected = controller.manualInvoiceStatus.value == st;
              return ChoiceChip(
                label: Text(st),
                selected: selected,
                onSelected: (_) => controller.manualInvoiceStatus.value = st,
              );
            }).toList(),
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
