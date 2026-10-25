import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';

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
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(AppRadius.input),
      hoverColor: AppColors.hoverLight,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(
              () => Text(
                controller.selectedPeriod.value,
                style: AppTypography.r12.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 24),
            Icon(
              LucideIcons.chevronDown,
              size: 14,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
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
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildKpiCardTop(context, item),
          const SizedBox(height: 28),
          Text(
            item.title,
            style: AppTypography.r13.copyWith(
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          _buildKpiCardValue(context, item),
        ],
      ),
    );
  }

  Widget _buildKpiCardTop(BuildContext context, KpiMetricItem item) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            border: Border.all(color: theme.colorScheme.outline),
            borderRadius: BorderRadius.circular(AppRadius.input - 2),
          ),
          alignment: Alignment.center,
          child: Icon(item.icon, size: 18, color: theme.colorScheme.onSurface),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: item.badgeBg,
            borderRadius: BorderRadius.circular(AppRadius.chip - 2),
          ),
          child: Text(
            item.badgeText,
            style: AppTypography.r10.copyWith(
              fontSize: AppScale.font(11),
              color: item.badgeFg,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKpiCardValue(BuildContext context, KpiMetricItem item) {
    final theme = Theme.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            item.mainValue,
            style: AppTypography.h2.copyWith(
              fontSize: AppScale.font(28),
              color: theme.colorScheme.onSurface,
            ),
          ),
          if (item.subValue != null)
            Text(
              item.subValue!,
              style: AppTypography.r14.copyWith(
                fontSize: AppScale.font(15),
                color: AppColors.textSecondaryLight,
              ),
            ),
        ],
      ),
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
class _SubscriptionSummaryCard extends StatelessWidget {
  final bool isDesktop;
  const _SubscriptionSummaryCard({this.isDesktop = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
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
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(AppRadius.input),
      hoverColor: AppColors.hoverLight,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Plan',
              style: AppTypography.r12.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              LucideIcons.chevronDown,
              size: 14,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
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
                row.date,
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
    return Container(
      constraints: const BoxConstraints(minWidth: 62),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: row.bg,
        borderRadius: BorderRadius.circular(AppRadius.chip - 2),
      ),
      child: Text(
        row.status,
        textAlign: TextAlign.center,
        style: AppTypography.r10.copyWith(color: row.fg),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Subscription Status Chart Card
// -----------------------------------------------------------------------------
class _SubscriptionStatusChartCard extends StatelessWidget {
  const _SubscriptionStatusChartCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: const EdgeInsets.all(16),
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
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(AppRadius.input),
      hoverColor: AppColors.hoverLight,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'All',
              style: AppTypography.r12.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              LucideIcons.chevronDown,
              size: 14,
              color: theme.colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartBody(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildYAxis(context),
        const SizedBox(width: 12),
        Expanded(child: _buildBarsAndLabels(context)),
      ],
    );
  }

  Widget _buildYAxis(BuildContext context) {
    return SizedBox(
      height: 288,
      width: 28,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: DashboardController.chartYAxisLabels
            .map((label) => _YAxisLabel(label))
            .toList(),
      ),
    );
  }

  Widget _buildBarsAndLabels(BuildContext context) {
    return Column(
      children: [
        _buildBarColumns(context),
        const SizedBox(height: 12),
        _buildBarLabels(context),
      ],
    );
  }

  Widget _buildBarColumns(BuildContext context) {
    return SizedBox(
      height: 288,
      child: Row(
        children: DashboardController.statusBars
            .map((bar) => Expanded(child: _buildBarTrack(context, bar)))
            .toList(),
      ),
    );
  }

  Widget _buildBarTrack(BuildContext context, StatusBarItem bar) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.lightProgressTrack,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        alignment: Alignment.bottomCenter,
        child: FractionallySizedBox(
          heightFactor: bar.heightFactor,
          widthFactor: 1.0,
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarLabels(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: DashboardController.statusBars.map((bar) {
        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                bar.percentage,
                style: AppTypography.r13.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Text(
                bar.label,
                style: AppTypography.r12.copyWith(
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _YAxisLabel extends StatelessWidget {
  final String text;
  const _YAxisLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.r12.copyWith(
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondaryLight,
      ),
    );
  }
}
