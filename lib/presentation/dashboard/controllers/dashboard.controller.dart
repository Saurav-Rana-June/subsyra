import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:lucide_icons/lucide_icons.dart';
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

  // ---------------------------------------------------------------------------
  // KPI Datasets
  // ---------------------------------------------------------------------------
  static const List<KpiMetricItem> kpiMetrics = [
    KpiMetricItem(
      icon: LucideIcons.barChart2,
      badgeText: '↗ 12%',
      badgeBg: AppColors.successContainer,
      badgeFg: AppColors.successText,
      title: 'Monthly Recurring Revenue',
      mainValue: '\$ 50,000',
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

  // ---------------------------------------------------------------------------
  // Subscription Table Datasets
  // ---------------------------------------------------------------------------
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
      status: 'Renewing',
      bg: AppColors.infoContainer,
      fg: AppColors.infoText,
    ),
    SubscriptionRow(
      name: 'Kestrel Analytics',
      date: '07.12.2026',
      status: 'Active',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
    ),
    SubscriptionRow(
      name: 'Orbit Health',
      date: '19.11.2026',
      status: 'Paused',
      bg: AppColors.warningContainer,
      fg: AppColors.warningText,
    ),
    SubscriptionRow(
      name: 'Pinecrest Retail',
      date: '26.12.2026',
      status: 'Active',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
    ),
    SubscriptionRow(
      name: 'Lumen Media',
      date: '12.11.2026',
      status: 'Cancelled',
      bg: AppColors.dangerContainer,
      fg: AppColors.dangerText,
    ),
    SubscriptionRow(
      name: 'Vantage Cloud',
      date: '30.11.2026',
      status: 'Renewing',
      bg: AppColors.infoContainer,
      fg: AppColors.infoText,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Chart Status Bar Datasets
  // ---------------------------------------------------------------------------
  static const List<StatusBarItem> statusBars = [
    StatusBarItem(heightFactor: 0.72, percentage: '72%', label: 'Active'),
    StatusBarItem(heightFactor: 0.14, percentage: '14%', label: 'Renewing'),
    StatusBarItem(heightFactor: 0.08, percentage: '8%', label: 'Paused'),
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

  // ---------------------------------------------------------------------------
  // Filter Options Datasets
  // ---------------------------------------------------------------------------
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
    'Renewing',
    'Paused',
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

  @override
  void onInit() {
    super.onInit();
    logger.i('DashboardController initialized');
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
  }

  void onPlanFilterChanged(String plan) {
    selectedPlanFilter.value = plan;
  }

  void onStatusFilterChanged(String status) {
    selectedStatusFilter.value = status;
  }
}
