import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/infrastructure/scenario/subsyra_scenario_kit.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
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
    return ScenarioRepaintBoundary(
      child: SubsyraScenarioKit(
        screenName: 'Dashboard Screen',
        onNavigateToScreen: (screenName) {
          if (screenName == 'Login Screen') {
            Get.offAllNamed(Routes.login);
          }
        },
        scenarios: [
          // 1. Executive Overview (Default Populated)
          Scenario.success(
            name: 'Executive Overview',
            group: 'Dashboard',
            isDefault: true,
            description:
                'Live KPIs, subscription summary ledger, and status distribution chart',
            metadata: const {'role': 'admin', 'state': 'populated'},
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isDesktop = screenWidth > 960;
              return _buildScrollableContent(
                context,
                isDesktop: isDesktop,
                overrideKpis: DashboardController.kpiMetrics,
                overrideRows: DashboardController.subscriptionRows,
                overrideBars: DashboardController.statusBars,
              );
            },
          ),

          // 2. Dashboard Loading Skeleton
          Scenario.loading(
            name: 'Loading Skeleton',
            group: 'Dashboard',
            description:
                'Shimmer skeleton loaders for KPI cards, table, and charts',
            metadata: const {'isLoading': true},
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isDesktop = screenWidth > 960;
              return _buildScrollableContent(
                context,
                isDesktop: isDesktop,
                forceLoading: true,
              );
            },
          ),

          // 3. Customer Account Hero View
          Scenario(
            name: 'Customer Account Hero',
            group: 'Customer',
            description:
                'Customer view showing active plan tier, next renewal date, and amount',
            metadata: const {'role': 'customer', 'plan': 'Growth Plan'},
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isDesktop = screenWidth > 960;
              return _buildScrollableContent(
                context,
                isDesktop: isDesktop,
                forceCustomer: true,
                forcePlanName: 'Growth Plan',
                overrideKpis: DashboardController.customerKpiMetrics,
                overrideRows: DashboardController.customerSubscriptionRows,
                overrideBars: DashboardController.customerStatusBars,
              );
            },
          ),

          // 4. Empty State (Zero Activity)
          Scenario.empty(
            name: 'Empty Dashboard',
            group: 'Dashboard',
            description:
                'Clean slate state for new organizations with zero subscriptions and activity',
            metadata: const {'state': 'empty', 'subscriptions_count': 0},
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isDesktop = screenWidth > 960;
              return _buildScrollableContent(
                context,
                isDesktop: isDesktop,
                forceEmpty: true,
              );
            },
          ),

          // 5. Server Error State
          Scenario.error(
            name: 'Server Error 500',
            group: 'Errors',
            description:
                'Simulated backend communication failure displaying retry banner',
            metadata: const {'status_code': 500, 'error': 'Network timeout'},
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isDesktop = screenWidth > 960;
              return _buildScrollableContent(
                context,
                isDesktop: isDesktop,
                forceErrorMessage:
                    'Unable to load dashboard analytics. Please check your connection and retry.',
              );
            },
          ),

          // 6. High Churn Alert State
          Scenario(
            name: 'High Churn Alert',
            group: 'Analytics',
            description:
                'Elevated churn rate warning state with past-due and cancelled subscription distribution',
            metadata: const {'churn_rate': '6.8%', 'alert': 'critical'},
            builder: (context) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isDesktop = screenWidth > 960;
              return _buildScrollableContent(
                context,
                isDesktop: isDesktop,
                overrideKpis: DashboardController.highChurnKpis,
                overrideRows: DashboardController.subscriptionRows,
                overrideBars: DashboardController.statusBars,
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Main Scrollable Content Area
  // ---------------------------------------------------------------------------
  Widget _buildScrollableContent(
    BuildContext context, {
    required bool isDesktop,
    bool? forceLoading,
    bool? forceCustomer,
    bool? forceEmpty,
    String? forceErrorMessage,
    String? forcePlanName,
    List<KpiMetricItem>? overrideKpis,
    List<SubscriptionRow>? overrideRows,
    List<StatusBarItem>? overrideBars,
  }) {
    final theme = Theme.of(context);
    final globalController = Get.isRegistered<GlobalController>()
        ? GlobalController.to
        : null;

    final isCustomer = forceCustomer ??
        (globalController?.can(AppFeature.dashboardPersonalHero) ?? false);
    final showAdminOverview = forceCustomer == true
        ? false
        : (globalController?.can(AppFeature.dashboardPlatformOverview) ??
            true);
    final showCustomerOverview = isCustomer;
    final showMetricsSection = showAdminOverview || showCustomerOverview;
    final useCustomerPresentation = isCustomer && !showAdminOverview;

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
            if (forceErrorMessage != null) ...[
              _buildErrorBanner(context, forceErrorMessage),
              const SizedBox(height: 20),
            ],
            if (isCustomer) ...[
              _buildCustomerAlertBanners(context),
              _buildCustomerSummaryHero(
                context,
                isDesktop: isDesktop,
                forceLoading: forceLoading,
                forcePlanName: forcePlanName,
              ),
              const SizedBox(height: 24),
            ],
            if (showMetricsSection) ...[
              _buildOverviewHeaderRow(
                context,
                isCustomerView: useCustomerPresentation,
              ),
              const SizedBox(height: 24),
              _buildKpiSection(
                context,
                isDesktop: isDesktop,
                forceLoading: forceLoading,
                forceEmpty: forceEmpty,
                overrideKpis: useCustomerPresentation && overrideKpis == null
                    ? (forceEmpty == true
                        ? DashboardController.customerEmptyKpis
                        : DashboardController.customerKpiMetrics)
                    : overrideKpis,
                fallbackKpis: useCustomerPresentation
                    ? (forceEmpty == true
                        ? DashboardController.customerEmptyKpis
                        : controller.customerCurrentKpis)
                    : null,
              ),
              const SizedBox(height: 24),
              _buildLowerSection(
                context,
                isDesktop: isDesktop,
                forceLoading: forceLoading,
                forceEmpty: forceEmpty,
                overrideRows: useCustomerPresentation && overrideRows == null
                    ? DashboardController.customerSubscriptionRows
                    : overrideRows,
                overrideBars: useCustomerPresentation && overrideBars == null
                    ? DashboardController.customerStatusBars
                    : overrideBars,
                isCustomerView: useCustomerPresentation,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(BuildContext context, String message) {
    return Container(
      key: const ValueKey('dashboard_error_banner'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.dangerContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.dangerBorder),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.alertTriangle,
            color: AppColors.dangerText,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTypography.r14.copyWith(
                color: AppColors.dangerText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          CustomTextButton(
            text: 'Retry',
            foregroundColor: AppColors.dangerText,
            fontWeight: FontWeight.w600,
            onPressed: () => controller.fetchDashboardData(),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerSummaryHero(
    BuildContext context, {
    required bool isDesktop,
    bool? forceLoading,
    String? forcePlanName,
  }) {
    final theme = Theme.of(context);

    if (forceLoading == true) {
      return CustomCustomerHeroLoader(isDesktop: isDesktop);
    }

    return Obx(() {
      if (controller.isLoading.value) {
        return CustomCustomerHeroLoader(isDesktop: isDesktop);
      }
      final hero = controller.customerHero;
      final planName =
          forcePlanName ??
          (hero?.planName.isNotEmpty == true ? hero!.planName : 'Growth Plan');
      final statusLabel = hero?.status.isNotEmpty == true
          ? hero!.status
          : 'ACTIVE';
      final statusBg = hero?.statusBg ?? AppColors.successContainer;
      final statusFg = hero?.statusFg ?? AppColors.successText;
      final billingSubtitle =
          hero?.billingSubtitle ??
          'Next billing · 24.11.2026 · ₹1,768.82 (via Razorpay)';

      return CustomPrimaryCard(
        key: const ValueKey('customer_hero_card'),
        width: double.infinity,
        padding: EdgeInsets.all(isDesktop ? 24 : 16),
        child: SizedBox(
          width: double.infinity,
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
                            planName,
                            style: AppTypography.h2.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 10),
                          CustomStatusBadge(
                            label: statusLabel,
                            backgroundColor: statusBg,
                            textColor: statusFg,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        billingSubtitle,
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
                    key: const ValueKey('customer_view_invoices_btn'),
                    text: 'View Invoices',
                    iconData: LucideIcons.fileText,
                    height: 42,
                    onPressed: () {
                      if (Get.isRegistered<LandingController>()) {
                        Get.find<LandingController>().onNavigate(
                          Routes.invoices,
                        );
                      }
                    },
                  ),
                  CustomPrimaryButton(
                    key: const ValueKey('customer_manage_plan_btn'),
                    text: 'Manage Plan',
                    iconData: LucideIcons.arrowUpRight,
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: AppColors.lightSurface,
                    height: 42,
                    onPressed: () {
                      if (Get.isRegistered<LandingController>()) {
                        Get.find<LandingController>().onNavigate(
                          Routes.subscriptions,
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Overview Header Row
  // ---------------------------------------------------------------------------
  Widget _buildCustomerAlertBanners(BuildContext context) {
    return Obx(() {
      final hero = controller.customerHero;
      final normalized = (hero?.status ?? 'ACTIVE').toUpperCase();
      final isPastDue =
          normalized == 'PAST_DUE' || normalized == 'PAST DUE';
      final isInactive =
          normalized == 'INACTIVE' ||
          normalized == 'EXPIRED' ||
          normalized == 'NO ACTIVE PLAN';

      if (!isPastDue && !isInactive) {
        return const SizedBox.shrink();
      }

      if (isPastDue) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CustomInfoBanner.danger(
            title: 'Payment failed — action required',
            description:
                'We could not process your latest renewal. Update your payment method or pay now to avoid interruption.',
            action: CustomPrimaryButton(
              text: 'Pay Now',
              height: 40,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              onPressed: () {
                if (Get.isRegistered<LandingController>()) {
                  Get.find<LandingController>().onNavigate(Routes.subscriptions);
                }
              },
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: CustomInfoBanner.info(
          title: 'No active subscription',
          description:
              'Browse plans to start or restore your subscription when you are ready.',
          action: CustomOutlinedButton(
            text: 'Browse Plans',
            height: 40,
            onPressed: () {
              if (Get.isRegistered<LandingController>()) {
                Get.find<LandingController>().onNavigate(Routes.plans);
              }
            },
          ),
        ),
      );
    });
  }

  Widget _buildOverviewHeaderRow(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            isCustomerView ? 'Your overview' : 'Overview',
            key: const ValueKey('overview_title'),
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
        key: const ValueKey('period_filter_button'),
        value: controller.selectedPeriod.value,
        items: controller.dynamicPeriodOptions,
        onSelected: controller.onPeriodFilterChanged,
        spacing: 24,
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KPI Section Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildKpiSection(
    BuildContext context, {
    required bool isDesktop,
    bool? forceLoading,
    bool? forceEmpty,
    List<KpiMetricItem>? overrideKpis,
    List<KpiMetricItem>? fallbackKpis,
  }) {
    if (forceLoading == true) {
      return CustomKpiCardLoader.section(isDesktop: isDesktop);
    }
    return Obx(() {
      if (controller.isLoading.value) {
        return CustomKpiCardLoader.section(isDesktop: isDesktop);
      }
      final adminEmpty = DashboardController.emptyKpis;
      final metrics = forceEmpty == true
          ? (fallbackKpis ?? adminEmpty)
          : (overrideKpis ??
              fallbackKpis ??
              controller.currentKpis);
      final kpiCards = [
        for (int i = 0; i < metrics.length; i++)
          _buildKpiCard(context, metrics[i], i),
      ];

      if (kpiCards.isEmpty) {
        return const SizedBox.shrink();
      }

      if (isDesktop) {
        return Row(
          children: [
            for (int i = 0; i < kpiCards.length; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(child: kpiCards[i]),
            ],
          ],
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 540;
          if (isTablet) {
            final firstRow = kpiCards.take(2).toList();
            final secondRow = kpiCards.skip(2).toList();
            return Column(
              children: [
                Row(
                  children: [
                    for (int i = 0; i < firstRow.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(child: firstRow[i]),
                    ],
                  ],
                ),
                if (secondRow.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (int i = 0; i < secondRow.length; i++) ...[
                        if (i > 0) const SizedBox(width: 16),
                        Expanded(child: secondRow[i]),
                      ],
                    ],
                  ),
                ],
              ],
            );
          }

          return Column(
            children: [
              for (int i = 0; i < kpiCards.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                kpiCards[i],
              ],
            ],
          );
        },
      );
    });
  }

  Widget _buildKpiCard(BuildContext context, KpiMetricItem item, int index) {
    final theme = Theme.of(context);
    return CustomKpiCard(
      key: ValueKey('kpi_card_$index'),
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
  Widget _buildLowerSection(
    BuildContext context, {
    required bool isDesktop,
    bool? forceLoading,
    bool? forceEmpty,
    List<SubscriptionRow>? overrideRows,
    List<StatusBarItem>? overrideBars,
    bool isCustomerView = false,
  }) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 6,
            child: _SubscriptionSummaryCard(
              isDesktop: true,
              forceLoading: forceLoading,
              forceEmpty: forceEmpty,
              overrideRows: overrideRows,
              isCustomerView: isCustomerView,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 5,
            child: _SubscriptionStatusChartCard(
              forceLoading: forceLoading,
              forceEmpty: forceEmpty,
              overrideBars: overrideBars,
              isCustomerView: isCustomerView,
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        _SubscriptionSummaryCard(
          isDesktop: false,
          forceLoading: forceLoading,
          forceEmpty: forceEmpty,
          overrideRows: overrideRows,
          isCustomerView: isCustomerView,
        ),
        const SizedBox(height: 16),
        _SubscriptionStatusChartCard(
          forceLoading: forceLoading,
          forceEmpty: forceEmpty,
          overrideBars: overrideBars,
          isCustomerView: isCustomerView,
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Subscription Summary Card
// -----------------------------------------------------------------------------
class _SubscriptionSummaryCard extends GetView<DashboardController> {
  final bool isDesktop;
  final bool? forceLoading;
  final bool? forceEmpty;
  final List<SubscriptionRow>? overrideRows;
  final bool isCustomerView;

  const _SubscriptionSummaryCard({
    this.isDesktop = true,
    this.forceLoading,
    this.forceEmpty,
    this.overrideRows,
    this.isCustomerView = false,
  });

  @override
  Widget build(BuildContext context) {
    if (forceLoading == true) {
      return CustomSubscriptionSummaryLoader(isDesktop: isDesktop);
    }
    return Obx(() {
      if (controller.isLoading.value) {
        return CustomSubscriptionSummaryLoader(isDesktop: isDesktop);
      }
      return CustomPrimaryCard(
        key: const ValueKey('subscription_summary_card'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isCustomerView: isCustomerView),
            const SizedBox(height: 12),
            if (forceEmpty == true)
              _buildEmptyPlaceholder(context, isCustomerView: isCustomerView)
            else if (isDesktop)
              _buildTableContent(context, isCustomerView: isCustomerView)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: 440,
                  child: _buildTableContent(
                    context,
                    isCustomerView: isCustomerView,
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildEmptyPlaceholder(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.inbox,
              size: 36,
              color: AppColors.textMutedLight,
            ),
            const SizedBox(height: 8),
            Text(
              isCustomerView
                  ? 'You have no subscriptions yet'
                  : 'No subscriptions recorded yet',
              style: AppTypography.r13.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            isCustomerView ? 'My subscriptions' : 'Subscription summary',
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
        key: const ValueKey('plan_filter_button'),
        value: controller.selectedPlanFilter.value,
        items: controller.dynamicPlanOptions,
        onSelected: controller.onPlanFilterChanged,
      ),
    );
  }

  Widget _buildTableContent(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
    return Column(
      children: [
        _buildTableHeader(context, isCustomerView: isCustomerView),
        _buildTableRows(context),
      ],
    );
  }

  Widget _buildTableHeader(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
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
              isCustomerView ? 'Plan' : 'Customer',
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
    if (overrideRows != null) {
      return _buildRowList(context, overrideRows!);
    }
    return Obx(() {
      final rows = controller.currentSubscriptionRows;
      return _buildRowList(context, rows);
    });
  }

  Widget _buildRowList(BuildContext context, List<SubscriptionRow> rows) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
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
  final bool? forceLoading;
  final bool? forceEmpty;
  final List<StatusBarItem>? overrideBars;
  final bool isCustomerView;

  const _SubscriptionStatusChartCard({
    this.forceLoading,
    this.forceEmpty,
    this.overrideBars,
    this.isCustomerView = false,
  });

  @override
  Widget build(BuildContext context) {
    if (forceLoading == true) {
      return const CustomStatusChartLoader();
    }
    return Obx(() {
      if (controller.isLoading.value) {
        return const CustomStatusChartLoader();
      }
      return CustomPrimaryCard(
        key: const ValueKey('subscription_status_chart_card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, isCustomerView: isCustomerView),
            const SizedBox(height: 16),
            if (forceEmpty == true)
              _buildEmptyChartPlaceholder(context, isCustomerView: isCustomerView)
            else
              _buildChartBody(context),
          ],
        ),
      );
    });
  }

  Widget _buildEmptyChartPlaceholder(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.barChart2,
              size: 36,
              color: AppColors.textMutedLight,
            ),
            const SizedBox(height: 8),
            Text(
              isCustomerView
                  ? 'No subscription status data yet'
                  : 'No distribution data available',
              style: AppTypography.r13.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    bool isCustomerView = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            isCustomerView ? 'My subscription status' : 'Subscription Status',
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
        key: const ValueKey('status_filter_button'),
        value: controller.selectedStatusFilter.value,
        items: controller.dynamicStatusOptions,
        onSelected: controller.onStatusFilterChanged,
      ),
    );
  }

  Widget _buildChartBody(BuildContext context) {
    if (overrideBars != null) {
      return _buildBarChart(context, overrideBars!);
    }
    return Obx(() {
      final bars = controller.currentStatusBars;
      return _buildBarChart(context, bars);
    });
  }

  Widget _buildBarChart(BuildContext context, List<StatusBarItem> bars) {
    return CustomBarChart(
      items: bars
          .map(
            (bar) => CustomBarChartItem(
              heightFactor: bar.heightFactor,
              label: bar.label,
              valueLabel: bar.percentage,
            ),
          )
          .toList(),
      yAxisLabels: controller.dynamicChartYAxisLabels,
    );
  }
}
