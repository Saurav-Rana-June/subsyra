import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subsyra Dashboard Screen.
///
/// Follows Clean Architecture and the screen clean code rule:
/// contains purely declarative UI broken into focused, reusable helper methods.
/// Fully theme-driven: all colors, surfaces, and typographies are resolved
/// through [Theme.of], [AppColors], [AppTypography], and [AppRadius] according
/// to clean_code.mdc.
/// All data models, datasets, and reactive state are owned by [DashboardController].
class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  /// Backwards-compatible aliases for external callers and widget tests
  static List<SubscriptionRow> get subscriptionRows =>
      DashboardController.subscriptionRows;
  static List<StatusBarItem> get statusBars => DashboardController.statusBars;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;

    return _buildScrollableContent(context, isDesktop: isDesktop);
  }

  // ---------------------------------------------------------------------------
  // Main Scrollable Content Area
  // ---------------------------------------------------------------------------
  Widget _buildScrollableContent(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final theme = Theme.of(context);
    final globalController = Get.isRegistered<GlobalController>()
        ? GlobalController.to
        : null;

    final isCustomer = globalController?.isCustomer ?? false;

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: isDesktop ? 24 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isCustomer) ...[
              _buildCustomerSummaryHero(context, isDesktop: isDesktop),
              const SizedBox(height: 24),
            ],
            _buildOverviewHeaderRow(context),
            const SizedBox(height: 24),
            _buildKpiSection(context, isDesktop: isDesktop),
            const SizedBox(height: 24),
            _buildLowerSection(context, isDesktop: isDesktop),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSummaryHero(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final theme = Theme.of(context);

    return CustomPrimaryCard(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Wrap(
        spacing: 20,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.accentOrange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.sparkles,
                  color: AppColors.accentOrange,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Growth Plan',
                        style: AppTypography.h2.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const CustomStatusBadge(
                        label: 'ACTIVE',
                        backgroundColor: AppColors.successContainer,
                        textColor: AppColors.successText,
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Next billing · 24.11.2026 · ₹1,768.82 (via Razorpay)',
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              CustomOutlinedButton(
                text: 'View Invoices',
                iconData: LucideIcons.fileText,
                height: 42,
                onPressed: () {
                  if (Get.isRegistered<LandingController>()) {
                    Get.find<LandingController>().onNavigate(Routes.invoices);
                  }
                },
              ),
              CustomPrimaryButton(
                text: 'Manage Plan',
                iconData: LucideIcons.arrowUpRight,
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.lightSurface,
                height: 42,
                onPressed: () {
                  if (Get.isRegistered<LandingController>()) {
                    Get.find<LandingController>()
                        .onNavigate(Routes.subscriptions);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Overview Header Row
  // ---------------------------------------------------------------------------
  Widget _buildOverviewHeaderRow(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Overview',
            style: AppTypography.h2.copyWith(
              fontSize: AppScale.font(22),
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildPeriodFilterButton(context),
      ],
    );
  }

  Widget _buildPeriodFilterButton(BuildContext context) {
    return Obx(
      () => CustomFilterButton<String>(
        value: controller.selectedPeriod.value,
        items: DashboardController.periodOptions,
        onSelected: controller.onPeriodFilterChanged,
        spacing: 24,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KPI Section Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildKpiSection(BuildContext context, {required bool isDesktop}) {
    final kpiCards = DashboardController.kpiMetrics
        .map((item) => _buildKpiCard(context, item))
        .toList();

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: kpiCards[0]),
          const SizedBox(width: 16),
          Expanded(child: kpiCards[1]),
          const SizedBox(width: 16),
          Expanded(child: kpiCards[2]),
          const SizedBox(width: 16),
          Expanded(child: kpiCards[3]),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 540;
        if (isTablet) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: kpiCards[0]),
                  const SizedBox(width: 16),
                  Expanded(child: kpiCards[1]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: kpiCards[2]),
                  const SizedBox(width: 16),
                  Expanded(child: kpiCards[3]),
                ],
              ),
            ],
          );
        }

        return Column(
          children: [
            kpiCards[0],
            const SizedBox(height: 16),
            kpiCards[1],
            const SizedBox(height: 16),
            kpiCards[2],
            const SizedBox(height: 16),
            kpiCards[3],
          ],
        );
      },
    );
  }

  Widget _buildKpiCard(BuildContext context, KpiMetricItem item) {
    final theme = Theme.of(context);
    return CustomKpiCard(
      icon: Icon(item.icon, size: 18, color: theme.colorScheme.onSurface),
      badgeText: item.badgeText,
      badgeBackgroundColor: item.badgeBg,
      badgeTextColor: item.badgeFg,
      title: item.title,
      value: item.mainValue,
      subValue: item.subValue,
    );
  }

  // ---------------------------------------------------------------------------
  // Lower Row: Summary Table + Status Chart
  // ---------------------------------------------------------------------------
  Widget _buildLowerSection(BuildContext context, {required bool isDesktop}) {
    if (isDesktop) {
      return const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 6, child: _SubscriptionSummaryCard(isDesktop: true)),
          SizedBox(width: 16),
          Expanded(flex: 5, child: _SubscriptionStatusChartCard()),
        ],
      );
    }

    return const Column(
      children: [
        _SubscriptionSummaryCard(isDesktop: false),
        SizedBox(height: 16),
        _SubscriptionStatusChartCard(),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Subscription Summary Card
// -----------------------------------------------------------------------------
class _SubscriptionSummaryCard extends GetView<DashboardController> {
  final bool isDesktop;
  const _SubscriptionSummaryCard({this.isDesktop = true});

  @override
  Widget build(BuildContext context) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 12),
          if (isDesktop)
            _buildTableContent(context)
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: 440, child: _buildTableContent(context)),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Subscription summary',
            overflow: TextOverflow.ellipsis,
            style: AppTypography.h3.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildPlanDropdown(context),
      ],
    );
  }

  Widget _buildPlanDropdown(BuildContext context) {
    return Obx(
      () => CustomFilterButton<String>(
        value: controller.selectedPlanFilter.value,
        items: DashboardController.planOptions,
        onSelected: controller.onPlanFilterChanged,
      ),
    );
  }

  Widget _buildTableContent(BuildContext context) {
    return Column(
      children: [_buildTableHeader(context), _buildTableRows(context)],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: Text(
              'Customer',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'Renewal Date',
              textAlign: TextAlign.center,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              'Status',
              textAlign: TextAlign.right,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRows(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: DashboardController.subscriptionRows.length,
      itemBuilder: (context, index) {
        final row = DashboardController.subscriptionRows[index];
        return _buildTableRowItem(context, row);
      },
    );
  }

  Widget _buildTableRowItem(BuildContext context, SubscriptionRow row) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {},
      hoverColor: AppColors.hoverLight,
      borderRadius: BorderRadius.circular(AppRadius.chip - 2),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Expanded(
              flex: 7,
              child: Text(
                row.name,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.r12.copyWith(
                  fontWeight: FontWeight.w400,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Text(
                AppDateFormat.formatDateFromString(row.date),
                textAlign: TextAlign.center,
                style: AppTypography.r12.copyWith(
                  fontWeight: FontWeight.w400,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Align(
                alignment: Alignment.centerRight,
                child: _buildStatusBadge(row),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(SubscriptionRow row) {
    return CustomStatusBadge(
      label: row.status,
      backgroundColor: row.bg,
      textColor: row.fg,
      minWidth: 62,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Subscription Status Chart Card
// -----------------------------------------------------------------------------
class _SubscriptionStatusChartCard extends GetView<DashboardController> {
  const _SubscriptionStatusChartCard();

  @override
  Widget build(BuildContext context) {
    return CustomPrimaryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 16),
          _buildChartBody(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Subscription Status',
            overflow: TextOverflow.ellipsis,
            style: AppTypography.h3.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 12),
        _buildStatusDropdown(context),
      ],
    );
  }

  Widget _buildStatusDropdown(BuildContext context) {
    return Obx(
      () => CustomFilterButton<String>(
        value: controller.selectedStatusFilter.value,
        items: DashboardController.statusOptions,
        onSelected: controller.onStatusFilterChanged,
      ),
    );
  }

  Widget _buildChartBody(BuildContext context) {
    return CustomBarChart(
      items: DashboardController.statusBars
          .map(
            (bar) => CustomBarChartItem(
              heightFactor: bar.heightFactor,
              label: bar.label,
              valueLabel: bar.percentage,
            ),
          )
          .toList(),
      yAxisLabels: DashboardController.chartYAxisLabels,
    );
  }
}
