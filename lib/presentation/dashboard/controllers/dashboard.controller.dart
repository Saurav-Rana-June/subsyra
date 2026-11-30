import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/data/models/dashboard/dashboard_dto.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/dashboard_service.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Data model representing a row in the Subscription Summary table.
class SubscriptionRow {
  final String name;
  final String date;
  final String status;
  final Color bg;
  final Color fg;

  const SubscriptionRow({
    required this.name,
    required this.date,
    required this.status,
    required this.bg,
    required this.fg,
  });
}

/// Data model representing a column bar in the Subscription Status chart.
class StatusBarItem {
  final double heightFactor;
  final String percentage;
  final String label;

  const StatusBarItem({
    required this.heightFactor,
    required this.percentage,
    required this.label,
  });
}

/// Data model representing an overview KPI metric card.
class KpiMetricItem {
  final IconData icon;
  final String badgeText;
  final Color badgeBg;
  final Color badgeFg;
  final String title;
  final String mainValue;
  final String? subValue;

  const KpiMetricItem({
    required this.icon,
    required this.badgeText,
    required this.badgeBg,
    required this.badgeFg,
    required this.title,
    required this.mainValue,
    this.subValue,
  });
}

/// Controller managing business logic, state, and datasets for [DashboardScreen].
class DashboardController extends GetxController {
  final Logger logger = Logger();
  final DashboardService _dashboardService = DashboardService();

  // ---------------------------------------------------------------------------
  // Fallback Datasets (Used during initial state or offline fallback)
  // ---------------------------------------------------------------------------
  static const List<KpiMetricItem> kpiMetrics = [
    KpiMetricItem(
      icon: LucideIcons.barChart2,
      badgeText: '↗ 12%',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Monthly Recurring Revenue',
      mainValue: '₹ 50,000',
    ),
    KpiMetricItem(
      icon: LucideIcons.refreshCw,
      badgeText: '↗ 9%',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Active Subscriptions',
      mainValue: '1,240',
      subValue: ' / 1,500',
    ),
    KpiMetricItem(
      icon: LucideIcons.trendingUp,
      badgeText: '↗ 5%',
      badgeBg: AppColors.dangerContainer,
      badgeFg: AppColors.dangerText,
      title: 'Churn Rate',
      mainValue: '2.4',
      subValue: ' %',
    ),
    KpiMetricItem(
      icon: LucideIcons.fileText,
      badgeText: '↘ 15%',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Overdue Invoices',
      mainValue: '18',
      subValue: ' / 240',
    ),
  ];

  static const List<KpiMetricItem> emptyKpis = [
    KpiMetricItem(
      icon: LucideIcons.barChart2,
      badgeText: '0%',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Monthly Recurring Revenue',
      mainValue: '₹ 0',
    ),
    KpiMetricItem(
      icon: LucideIcons.refreshCw,
      badgeText: '0%',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Active Subscriptions',
      mainValue: '0',
      subValue: ' / 0',
    ),
    KpiMetricItem(
      icon: LucideIcons.trendingUp,
      badgeText: '0%',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Churn Rate',
      mainValue: '0.0',
      subValue: ' %',
    ),
    KpiMetricItem(
      icon: LucideIcons.fileText,
      badgeText: '0%',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Overdue Invoices',
      mainValue: '0',
      subValue: ' / 0',
    ),
  ];

  /// Customer-scoped KPI fallbacks (mirrors `GET /api/dashboard` customer persona).
  static const List<KpiMetricItem> customerKpiMetrics = [
    KpiMetricItem(
      icon: LucideIcons.refreshCw,
      badgeText: 'Active',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Active Subscriptions',
      mainValue: '1',
      subValue: ' / 1',
    ),
    KpiMetricItem(
      icon: LucideIcons.barChart2,
      badgeText: 'YTD',
      badgeBg: AppColors.infoContainer,
      badgeFg: AppColors.infoText,
      title: 'Total Amount Spent',
      mainValue: '₹ 5,306',
    ),
    KpiMetricItem(
      icon: LucideIcons.fileText,
      badgeText: '100%',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Invoices Paid',
      mainValue: '3',
      subValue: ' / 3',
    ),
    KpiMetricItem(
      icon: LucideIcons.trendingUp,
      badgeText: 'Auto-Pay',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Next Renewal',
      mainValue: '19 Days',
    ),
  ];

  static const List<KpiMetricItem> customerEmptyKpis = [
    KpiMetricItem(
      icon: LucideIcons.refreshCw,
      badgeText: '—',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Active Subscriptions',
      mainValue: '0',
      subValue: ' / 0',
    ),
    KpiMetricItem(
      icon: LucideIcons.barChart2,
      badgeText: '—',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Total Amount Spent',
      mainValue: '₹ 0',
    ),
    KpiMetricItem(
      icon: LucideIcons.fileText,
      badgeText: '—',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Invoices Paid',
      mainValue: '0',
      subValue: ' / 0',
    ),
    KpiMetricItem(
      icon: LucideIcons.trendingUp,
      badgeText: '—',
      badgeBg: AppColors.lightInputBackground,
      badgeFg: AppColors.textMutedLight,
      title: 'Next Renewal',
      mainValue: 'N/A',
    ),
  ];

  static const List<SubscriptionRow> customerSubscriptionRows = [
    SubscriptionRow(
      name: 'Growth Plan',
      date: '24.11.2026',
      status: 'Active',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
    ),
  ];

  static const List<StatusBarItem> customerStatusBars = [
    StatusBarItem(heightFactor: 1.0, percentage: '100%', label: 'Active'),
    StatusBarItem(heightFactor: 0.0, percentage: '0%', label: 'Trialing'),
    StatusBarItem(heightFactor: 0.0, percentage: '0%', label: 'Past Due'),
    StatusBarItem(heightFactor: 0.0, percentage: '0%', label: 'Cancelled'),
  ];

  static const List<KpiMetricItem> highChurnKpis = [
    KpiMetricItem(
      icon: LucideIcons.barChart2,
      badgeText: '↘ 8%',
      badgeBg: AppColors.dangerContainer,
      badgeFg: AppColors.dangerText,
      title: 'Monthly Recurring Revenue',
      mainValue: '₹ 38,500',
    ),
    KpiMetricItem(
      icon: LucideIcons.refreshCw,
      badgeText: '↘ 15%',
      badgeBg: AppColors.dangerContainer,
      badgeFg: AppColors.dangerText,
      title: 'Active Subscriptions',
      mainValue: '890',
      subValue: ' / 1,500',
    ),
    KpiMetricItem(
      icon: LucideIcons.trendingUp,
      badgeText: '↗ 18%',
      badgeBg: AppColors.dangerContainer,
      badgeFg: AppColors.dangerText,
      title: 'Churn Rate',
      mainValue: '6.8',
      subValue: ' %',
    ),
    KpiMetricItem(
      icon: LucideIcons.fileText,
      badgeText: '↗ 42%',
      badgeBg: AppColors.dangerContainer,
      badgeFg: AppColors.dangerText,
      title: 'Overdue Invoices',
      mainValue: '48',
      subValue: ' / 240',
    ),
  ];

  static const List<SubscriptionRow> subscriptionRows = [
    SubscriptionRow(
      name: 'Northwind Labs',
      date: '25.12.2026',
      status: 'Active',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
    ),
    SubscriptionRow(
      name: 'Acme Studio',
      date: '24.11.2026',
      status: 'Active',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
    ),
    SubscriptionRow(
      name: 'Brightloop Co.',
      date: '01.11.2026',
      status: 'Trialing',
      bg: AppColors.infoContainer,
      fg: AppColors.infoText,
    ),
    SubscriptionRow(
      name: 'Orbit Health',
      date: '19.11.2026',
      status: 'Past Due',
      bg: AppColors.dangerContainer,
      fg: AppColors.dangerText,
    ),
    SubscriptionRow(
      name: 'Lumen Media',
      date: '12.11.2026',
      status: 'Cancelled',
      bg: AppColors.dangerContainer,
      fg: AppColors.dangerText,
    ),
  ];

  static const List<StatusBarItem> statusBars = [
    StatusBarItem(heightFactor: 0.72, percentage: '72%', label: 'Active'),
    StatusBarItem(heightFactor: 0.14, percentage: '14%', label: 'Trialing'),
    StatusBarItem(heightFactor: 0.08, percentage: '8%', label: 'Past Due'),
    StatusBarItem(heightFactor: 0.06, percentage: '6%', label: 'Cancelled'),
  ];

  static const List<String> chartYAxisLabels = [
    '100',
    '80',
    '60',
    '40',
    '20',
    '0',
  ];

  static const List<String> periodOptions = [
    'Last 7 Days',
    'Last 30 Days',
    'Last 90 Days',
    'This Year',
    'All Time',
  ];

  static const List<String> planOptions = [
    'Plan',
    'Starter',
    'Pro',
    'Enterprise',
  ];

  static const List<String> statusOptions = [
    'All',
    'Active',
    'Trialing',
    'Past Due',
    'Cancelled',
  ];

  // ---------------------------------------------------------------------------
  // Reactive Observables
  // ---------------------------------------------------------------------------
  final RxBool isLoading = false.obs;
  final RxBool isSidebarCollapsed = false.obs;
  final RxString currentRoute = '/dashboard'.obs;
  final RxString selectedPeriod = 'Last 30 Days'.obs;
  final RxString selectedPlanFilter = 'Plan'.obs;
  final RxString selectedStatusFilter = 'All'.obs;
  final RxInt selectedNavIndex = 0.obs;

  /// Dynamic API payload observable
  final Rxn<DashboardDataDto> dashboardData = Rxn<DashboardDataDto>();
  final RxnString errorMessage = RxnString(null);

  // ---------------------------------------------------------------------------
  // Dynamic Getters for UI
  // ---------------------------------------------------------------------------
  CustomerHeroDto? get customerHero => dashboardData.value?.customerHero;

  bool get isCustomerDashboardView =>
      Get.isRegistered<GlobalController>() && GlobalController.to.isCustomer;

  List<KpiMetricItem> get customerCurrentKpis {
    final metrics = dashboardData.value?.kpiMetrics;
    if (metrics != null && metrics.isNotEmpty) {
      return metrics
          .map(
            (m) => KpiMetricItem(
              icon: m.iconData,
              badgeText: m.badgeText,
              badgeBg: m.badgeBg,
              badgeFg: m.badgeFg,
              title: m.title,
              mainValue: m.mainValue,
              subValue: m.subValue,
            ),
          )
          .toList();
    }
    return customerKpiMetrics;
  }

  List<String> get dynamicPeriodOptions =>
      dashboardData.value?.periodOptions ?? periodOptions;

  List<String> get dynamicPlanOptions =>
      dashboardData.value?.subscriptionSummary.planOptions ?? planOptions;

  List<String> get dynamicStatusOptions =>
      dashboardData.value?.subscriptionStatusChart.statusOptions ??
      statusOptions;

  List<String> get dynamicChartYAxisLabels =>
      dashboardData.value?.subscriptionStatusChart.yAxisLabels ??
      chartYAxisLabels;

  List<KpiMetricItem> get currentKpis {
    final metrics = dashboardData.value?.kpiMetrics;
    if (metrics != null && metrics.isNotEmpty) {
      return metrics.map((m) {
        return KpiMetricItem(
          icon: m.iconData,
          badgeText: m.badgeText,
          badgeBg: m.badgeBg,
          badgeFg: m.badgeFg,
          title: m.title,
          mainValue: m.mainValue,
          subValue: m.subValue,
        );
      }).toList();
    }
    if (isCustomerDashboardView) {
      return customerCurrentKpis;
    }
    return kpiMetrics;
  }

  List<SubscriptionRow> get currentSubscriptionRows {
    final rows = dashboardData.value?.subscriptionSummary.rows;
    if (rows != null && rows.isNotEmpty) {
      return rows.map((r) {
        final name = isCustomerDashboardView
            ? ((r.planName?.trim().isNotEmpty == true)
                ? r.planName!.trim()
                : r.customerName)
            : r.customerName;
        return SubscriptionRow(
          name: name,
          date: r.formattedDate,
          status: r.displayStatus,
          bg: r.statusBg,
          fg: r.statusFg,
        );
      }).toList();
    }
    return isCustomerDashboardView ? customerSubscriptionRows : subscriptionRows;
  }

  List<StatusBarItem> get currentStatusBars {
    final bars = dashboardData.value?.subscriptionStatusChart.bars;
    if (bars != null && bars.isNotEmpty) {
      return bars.map((b) {
        return StatusBarItem(
          heightFactor: b.heightFactor,
          percentage: b.percentage,
          label: b.label,
        );
      }).toList();
    }
    return isCustomerDashboardView ? customerStatusBars : statusBars;
  }

  @override
  void onInit() {
    super.onInit();
    logger.i('DashboardController initialized');
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      fetchDashboardData();
    }
  }

  // ---------------------------------------------------------------------------
  // API Integration: Fetch Dashboard Data
  // ---------------------------------------------------------------------------
  Future<void> fetchDashboardData({bool silent = false}) async {
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) {
      return;
    }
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

      final response = await _dashboardService.getDashboardData(
        period: selectedPeriod.value,
        planFilter: selectedPlanFilter.value,
        statusFilter: selectedStatusFilter.value,
      );

      if (response.success && response.data != null) {
        dashboardData.value = response.data;
        logger.i('Dashboard data fetched successfully for role: ${response.data!.role}');
      } else {
        errorMessage.value = response.message ?? 'Failed to load dashboard data';
        logger.w('Dashboard fetch warning: ${response.message}');
      }
    } catch (e, stack) {
      logger.e('Error loading dashboard data: $e', error: e, stackTrace: stack);
      errorMessage.value = 'Failed to load dashboard data: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void toggleSidebar() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
  }

  void onNavigate(String route) {
    currentRoute.value = route;
    logger.i('Navigating to: $route');
  }

  void onPeriodFilterChanged(String period) {
    selectedPeriod.value = period;
    fetchDashboardData();
  }

  void onPlanFilterChanged(String plan) {
    selectedPlanFilter.value = plan;
    fetchDashboardData();
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
    fetchDashboardData();
  }
}
