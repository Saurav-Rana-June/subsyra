import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/infrastructure/scenario/subsyra_scenario_kit.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/analytics/controllers/analytics.controller.dart';
import 'package:subsyra/presentation/analytics/widgets/analytics_event_details_drawer.widget.dart';
import 'package:subsyra/presentation/analytics/widgets/analytics_revenue_chart.widget.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Full-featured Financial & SaaS intelligence analytics screen for Subsyra.
///
/// Implements:
/// - 6 Real-time KPI Performance Metric Cards (MRR, Net Revenue, Active Subscribers, Churn, Lost MRR, Gateway Success)
/// - Interactive dual-series Revenue Trend Chart with Daily/Monthly/Yearly grouping and tooltips
/// - Plan Mix & MRR contribution tier breakdown with stacked progress bar
/// - Subscription Lifecycle Distribution tracks (Active, Trialing, Past Due, Cancelled, Expired)
/// - Churn & Retention breakdown with Net MRR Movement ledger
/// - Razorpay Gateway Health diagnostics with top decline reasons & refund ratio
/// - High-Impact Events Ledger with slide-over drawer inspection
class AnalyticsScreen extends GetView<AnalyticsController> {
  const AnalyticsScreen({super.key, this.showStandaloneHeader = false});

  final bool showStandaloneHeader;

  @override
  Widget build(BuildContext context) {
    return SubsyraScenarioKit(
      scenarios: [
        Scenario.success(
          name: 'SaaS Intelligence (Default)',
          group: 'Analytics',
          isDefault: true,
          description: '6 live KPIs, dual-series revenue charts, plan mix, and event ledger',
          metadata: const {'view': 'full_dashboard'},
          builder: (context) => _buildScaffold(context),
        ),
        Scenario(
          name: 'Event Diagnostic Drawer',
          group: 'Analytics',
          description: 'Slide-over drawer inspecting payment reference, reason, and net MRR impact',
          metadata: const {'view': 'drawer_open'},
          builder: (context) {
            final sampleEvent = controller.recentEvents.isNotEmpty
                ? controller.recentEvents.first
                : const AnalyticsEventItem(
                    type: 'UPGRADE',
                    name: 'Northwind Labs Inc.',
                    plan: 'Enterprise Tier',
                    date: '24.11.2026',
                    amount: 8999.0,
                    isNegative: false,
                    payRef: 'pay_Nz92Kla8910B',
                    invoice: 'INV-2026-0042',
                    status: 'Captured',
                    note: 'Immediate self-service expansion upgrade',
                    bg: AppColors.successContainer,
                    fg: AppColors.successText,
                    statusBg: AppColors.successContainer,
                    statusFg: AppColors.successText,
                  );
            return _buildScaffold(context, forceEvent: sampleEvent);
          },
        ),
      ],
    );
  }

  Widget _buildScaffold(BuildContext context, {AnalyticsEventItem? forceEvent}) {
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

                // 6 KPI Metric Cards
                _buildKpiMetricsGrid(context, isDesktop: isDesktop),
                const SizedBox(height: 24),

                // Revenue Trend Section
                _buildRevenueTrendCard(context, isDesktop: isDesktop),
                const SizedBox(height: 24),

                // Plan Mix & Subscription Status Row
                _buildPlanMixAndStatusRow(context, isDesktop: isDesktop),
                const SizedBox(height: 24),

                // Churn & Retention + Payment Gateway Health Row
                _buildChurnAndGatewayRow(context, isDesktop: isDesktop),
                const SizedBox(height: 24),

                // Recent High-Impact Events Ledger Card
                _buildRecentEventsCard(context, isDesktop: isDesktop),
              ],
            ),
          ),

          // Slide-over Event Details Inspection Drawer
          if (forceEvent != null)
            AnalyticsEventDetailsDrawer(
              event: forceEvent,
              onClose: () {},
            )
          else
            Obx(() {
              final event = controller.selectedEvent.value;
              if (event == null) return const SizedBox.shrink();
              return AnalyticsEventDetailsDrawer(
                event: event,
                onClose: controller.closeEvent,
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
              'Analytics',
              style: AppTypography.h2.copyWith(
                fontSize: AppScale.font(isDesktop ? 26 : 22),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Financial & SaaS intelligence overview',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Date Range Dropdown
            Obx(
              () => CustomFilterButton<String>(
                label: controller.selectedRange.value,
                icon: LucideIcons.calendar,
                height: 44,
                items: controller.dateRangeOptions,
                onSelected: controller.onDateRange,
              ),
            ),
            const SizedBox(width: 12),

            // Export Report Action Button with Menu
            PopupMenuButton<String>(
              tooltip: 'Export Report',
              offset: const Offset(0, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppColors.lightBorder),
              ),
              color: AppColors.lightSurface,
              elevation: 4,
              onSelected: (val) {
                if (val == 'csv') controller.exportCsv();
                if (val == 'pdf') controller.exportPdf();
              },
              itemBuilder: (context) => [
                const PopupMenuItem<String>(
                  value: 'csv',
                  height: 44,
                  child: Text(
                    'Export as CSV',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'pdf',
                  height: 44,
                  child: Text(
                    'Export as PDF',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ],
              child: Container(
                height: 44,
                padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
                decoration: BoxDecoration(
                  color: AppColors.primaryDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.download,
                      size: 16,
                      color: AppColors.lightSurface,
                    ),
                    if (isDesktop) ...[
                      const SizedBox(width: 8),
                      const Text(
                        'Export Report',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.lightSurface,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 6 KPI Metric Cards Grid
  // ---------------------------------------------------------------------------
  Widget _buildKpiMetricsGrid(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      final items = controller.kpis;

      return LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 900;
          final cardWidth = isNarrow
              ? (constraints.maxWidth - 16) / 2
              : (constraints.maxWidth - 32) / 3;

          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: items.map((kpi) {
              return CustomKpiCard(
                width: cardWidth,
                title: kpi.label,
                value: kpi.value,
                subtitle: kpi.sub,
                iconData: kpi.icon,
                iconColor: AppColors.textPrimaryLight,
                iconBoxBorderColor: AppColors.lightBorder,
                badge: CustomStatusBadge(
                  label: kpi.badge,
                  backgroundColor: kpi.bg,
                  textColor: kpi.fg,
                  fontSize: 11,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              );
            }).toList(),
          );
        },
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Revenue Trend Card with Cadence Tab & Dual-Bar Chart
  // ---------------------------------------------------------------------------
  Widget _buildRevenueTrendCard(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final caption = controller.chartCaption;
        final currentCadence = controller.selectedCadence.value;
        final points = controller.revenuePoints;
        final maxGross = controller.maxChartGross;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Row: Title & Subtitle on Left, Legend & Cadence on Right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revenue trend',
                      style: AppTypography.h3.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      caption,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Legend
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Net revenue',
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Gross revenue',
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),

                    // Cadence Segment Tab
                    CustomSegmentTab.fromStrings(
                      tabs: controller.cadenceOptions,
                      selectedTab: currentCadence,
                      onTabSelected: controller.onCadence,
                      height: 36,
                      backgroundColor: AppColors.lightInputBackground,
                      selectedBackgroundColor: AppColors.primaryDark,
                      unselectedBackgroundColor: Colors.transparent,
                      selectedForegroundColor: AppColors.lightSurface,
                      unselectedForegroundColor: AppColors.textPrimaryLight,
                      borderRadius: BorderRadius.circular(12),
                      tabBorderRadius: BorderRadius.circular(9),
                      itemPadding: const EdgeInsets.symmetric(horizontal: 14),
                      animateTransitions: false,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Dual Series Revenue Chart
            AnalyticsRevenueChartWidget(
              points: points,
              maxGross: maxGross,
              chartHeight: 240,
            ),
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Plan Mix + Subscription Status (2-Column Cards)
  // ---------------------------------------------------------------------------
  Widget _buildPlanMixAndStatusRow(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isStacked = constraints.maxWidth < 900;

        final planMixCard = CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Plan mix',
                style: AppTypography.h3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Active subscriptions and MRR contribution by tier',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),

              // Horizontal Stacked Bar
              CustomStackedProgressBarWidget(
                height: 14,
                borderRadius: BorderRadius.circular(7),
                items: controller.planTiers
                    .map(
                      (t) => StackedProgressItem(
                        value: t.sharePercentage,
                        color: t.color,
                        tooltip: '${t.name}: ${t.shareText}',
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),

              // Breakdown Table
              Column(
                children: [
                  // Table Header
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            'Plan',
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Subscribers',
                            textAlign: TextAlign.right,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Share',
                            textAlign: TextAlign.right,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            'MRR',
                            textAlign: TextAlign.right,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'MRR share',
                            textAlign: TextAlign.right,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.lightBorder),

                  // Table Rows
                  ...controller.planTiers.map((t) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.lightBorderSubtle,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: t.color,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  t.name,
                                  style: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${t.subscribers}',
                              textAlign: TextAlign.right,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              t.shareText,
                              textAlign: TextAlign.right,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              controller.formatInr(t.mrr),
                              textAlign: TextAlign.right,
                              style: AppTypography.r13.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              t.mrrShareText,
                              textAlign: TextAlign.right,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        );

        final subscriptionStatusCard = CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Subscription status',
                style: AppTypography.h3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Lifecycle distribution across ${controller.totalStatusCount} subscriptions',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),

              // Status Bars List
              ...controller.subscriptionStatuses.map((s) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomStatusBadge(
                            label: s.label,
                            backgroundColor: s.bg,
                            textColor: s.fg,
                            fontSize: 11,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          RichText(
                            text: TextSpan(
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textPrimaryLight,
                              ),
                              children: [
                                TextSpan(
                                  text: '${s.count}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(
                                  text: ' · ${s.percentage}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      CustomProgressBar(
                        value: s.barRatio,
                        height: 8,
                        progressColor: s.barColor,
                        trackColor: AppColors.lightInputBackground,
                        borderRadius: BorderRadius.circular(4),
                        animated: false,
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );

        if (isStacked) {
          return Column(
            children: [
              planMixCard,
              const SizedBox(height: 24),
              subscriptionStatusCard,
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 14, child: planMixCard),
              const SizedBox(width: 24),
              Expanded(flex: 10, child: subscriptionStatusCard),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Churn & Retention + Payment Gateway Health (2-Column Cards)
  // ---------------------------------------------------------------------------
  Widget _buildChurnAndGatewayRow(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isStacked = constraints.maxWidth < 900;

        final churnCard = CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Churn & retention',
                style: AppTypography.h3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 2),
              Obx(
                () => Text(
                  '${controller.selectedRange.value} · churn rate ${controller.churnPercentage.toStringAsFixed(1)}%',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Churned Subscriptions Segmented Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Churned subscriptions',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    '${controller.totalChurnCount}',
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              CustomStackedProgressBarWidget(
                height: 14,
                borderRadius: BorderRadius.circular(7),
                items: [
                  StackedProgressItem(
                    value: controller.voluntaryChurnRatio,
                    color: AppColors.accentPurpleText,
                    tooltip:
                        'Voluntary cancellations: ${controller.voluntaryChurnCount}',
                  ),
                  StackedProgressItem(
                    value: controller.involuntaryChurnRatio,
                    color: AppColors.accentRose,
                    tooltip:
                        'Involuntary expirations: ${controller.involuntaryChurnCount}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.accentPurpleText,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      RichText(
                        text: TextSpan(
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                          children: [
                            const TextSpan(text: 'Voluntary cancellations '),
                            TextSpan(
                              text: '${controller.voluntaryChurnCount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.accentRose,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      RichText(
                        text: TextSpan(
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                          children: [
                            const TextSpan(text: 'Involuntary expirations '),
                            TextSpan(
                              text: '${controller.involuntaryChurnCount}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Net MRR Movement Ledger
              Text(
                'Net MRR movement',
                style: AppTypography.r13.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 12),
              ...controller.mrrMovements.map((m) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 96,
                        child: Text(
                          m.label,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                      Expanded(
                        child: CustomProgressBar(
                          value: m.ratio,
                          height: 10,
                          progressColor: m.color,
                          trackColor: AppColors.lightInputBackground,
                          borderRadius: BorderRadius.circular(5),
                          animated: false,
                        ),
                      ),
                      SizedBox(
                        width: 96,
                        child: Text(
                          m.valueFormatted,
                          textAlign: TextAlign.right,
                          style: AppTypography.r12.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 20, color: AppColors.lightBorder),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Net new MRR',
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  Text(
                    controller.netNewMrrFormatted,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final gatewayCard = CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Payment gateway health',
                style: AppTypography.h3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 2),
              Obx(
                () => Text(
                  '${controller.selectedRange.value} · Razorpay settlement attempts',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Attempts Segmented Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${controller.gatewayAttempts} attempts',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    '${controller.gatewaySuccessRate.toStringAsFixed(1)}% success',
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              CustomStackedProgressBarWidget(
                height: 14,
                borderRadius: BorderRadius.circular(7),
                items: [
                  StackedProgressItem(
                    value: controller.gatewaySettledRatio,
                    color: AppColors.successText,
                    tooltip: 'Settled: ${controller.gatewaySettled}',
                  ),
                  StackedProgressItem(
                    value: controller.gatewayFailedRatio,
                    color: AppColors.dangerText,
                    tooltip: 'Failed: ${controller.gatewayFailed}',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.successText,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      RichText(
                        text: TextSpan(
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                          children: [
                            const TextSpan(text: 'Settled '),
                            TextSpan(
                              text: '${controller.gatewaySettled}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.dangerText,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      RichText(
                        text: TextSpan(
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                          children: [
                            const TextSpan(text: 'Failed '),
                            TextSpan(
                              text: '${controller.gatewayFailed}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Top Decline Reasons
              Text(
                'Top decline reasons',
                style: AppTypography.r13.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 12),
              ...controller.declineReasons.map((d) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 140,
                        child: Text(
                          d.label,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                      Expanded(
                        child: CustomProgressBar(
                          value: d.ratio,
                          height: 10,
                          progressColor: AppColors.accentBlue,
                          trackColor: AppColors.lightInputBackground,
                          borderRadius: BorderRadius.circular(5),
                          animated: false,
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          '${d.count} · ${d.percentage}',
                          textAlign: TextAlign.right,
                          style: AppTypography.r12.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 8),

              // Refund Ratio Box
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Refund ratio (refunds ÷ gross volume)',
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      controller.refundRatioFormatted,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        if (isStacked) {
          return Column(
            children: [churnCard, const SizedBox(height: 24), gatewayCard],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: churnCard),
              const SizedBox(width: 24),
              Expanded(child: gatewayCard),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Recent High-Impact Events Ledger Card
  // ---------------------------------------------------------------------------
  Widget _buildRecentEventsCard(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Recent high-impact events',
            style: AppTypography.h3.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Activations, upgrades, proration adjustments, refunds and failures. Select a row to inspect it.',
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),

          // Events Table
          CustomPaginatedTable(
            minTableWidth: 900,
            currentPage: 1,
            totalPages: 1,
            columns: const [
              CustomTableColumn(
                label: 'Event',
                flex: 16,
                padding: EdgeInsets.only(left: 8),
              ),
              CustomTableColumn(label: 'Customer', flex: 20),
              CustomTableColumn(label: 'Plan', flex: 15),
              CustomTableColumn(label: 'Date', flex: 10),
              CustomTableColumn(
                label: 'Amount',
                flex: 11,
                headerAlignment: TextAlign.right,
              ),
              CustomTableColumn(
                label: '',
                fixedWidth: 44,
                alignment: Alignment.center,
              ),
            ],
            rows: controller.recentEvents.map((e) {
              return Container(
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppColors.lightBorderSubtle),
                  ),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: InkWell(
                  onTap: () => controller.openEvent(e),
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      // Event Badge
                      Expanded(
                        flex: 16,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: CustomStatusBadge(
                              label: e.type,
                              backgroundColor: e.bg,
                              textColor: e.fg,
                              fontSize: 11,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),

                      // Customer Avatar + Name & PayRef
                      Expanded(
                        flex: 20,
                        child: Row(
                          children: [
                            CustomUserAvatar(
                              name: e.name,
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
                                    e.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                  Text(
                                    e.payRef,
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

                      // Plan Name
                      Expanded(
                        flex: 15,
                        child: Text(
                          e.plan,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),

                      // Date
                      Expanded(
                        flex: 10,
                        child: Text(
                          e.date,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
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
                              e.amountFormatted,
                              style: AppTypography.r13.copyWith(
                                fontWeight: FontWeight.w600,
                                color: e.amountColor,
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Chevron Inspect Button
                      SizedBox(
                        width: 44,
                        child: IconButton(
                          icon: const Icon(
                            LucideIcons.chevronRight,
                            size: 16,
                            color: AppColors.textPrimaryLight,
                          ),
                          onPressed: () => controller.openEvent(e),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            showFooter: false,
          ),
        ],
      ),
    );
  }
}
