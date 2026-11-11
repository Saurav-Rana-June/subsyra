import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Single KPI metric item for Analytics overview.
class AnalyticsKpiItem {
  const AnalyticsKpiItem({
    required this.label,
    required this.value,
    required this.sub,
    required this.badge,
    required this.bg,
    required this.fg,
    required this.icon,
  });

  final String label;
  final String value;
  final String sub;
  final String badge;
  final Color bg;
  final Color fg;
  final IconData icon;
}

/// Data point for the dual-series Revenue Trend chart.
class AnalyticsRevenuePoint {
  const AnalyticsRevenuePoint({
    required this.label,
    required this.date,
    required this.net,
    required this.gross,
    required this.invoicesCount,
  });

  final String label;
  final String date;
  final double net;
  final double gross;
  final int invoicesCount;
}

/// Tier breakdown for the Plan Mix section.
class AnalyticsPlanMixTier {
  const AnalyticsPlanMixTier({
    required this.name,
    required this.subscribers,
    required this.price,
    required this.color,
    required this.sharePercentage,
    required this.shareText,
    required this.mrr,
    required this.mrrShareText,
  });

  final String name;
  final int subscribers;
  final double price;
  final Color color;
  final double sharePercentage;
  final String shareText;
  final double mrr;
  final String mrrShareText;
}

/// Status distribution item for the Subscription Status section.
class AnalyticsSubscriptionStatus {
  const AnalyticsSubscriptionStatus({
    required this.label,
    required this.count,
    required this.percentage,
    required this.barRatio,
    required this.bg,
    required this.fg,
    required this.barColor,
  });

  final String label;
  final int count;
  final String percentage;
  final double barRatio;
  final Color bg;
  final Color fg;
  final Color barColor;
}

/// Single item in the Net MRR Movement ledger.
class AnalyticsMrrMovement {
  const AnalyticsMrrMovement({
    required this.label,
    required this.valueFormatted,
    required this.ratio,
    required this.color,
  });

  final String label;
  final String valueFormatted;
  final double ratio;
  final Color color;
}

/// Top decline reason record for Gateway Health.
class AnalyticsDeclineReason {
  const AnalyticsDeclineReason({
    required this.label,
    required this.count,
    required this.percentage,
    required this.ratio,
  });

  final String label;
  final int count;
  final String percentage;
  final double ratio;
}

/// High-impact financial/lifecycle event item.
class AnalyticsEventItem {
  const AnalyticsEventItem({
    required this.type,
    required this.name,
    required this.plan,
    required this.date,
    required this.amount,
    required this.isNegative,
    required this.payRef,
    required this.invoice,
    required this.status,
    required this.note,
    required this.bg,
    required this.fg,
    required this.statusBg,
    required this.statusFg,
  });

  final String type;
  final String name;
  final String plan;
  final String date;
  final double amount;
  final bool isNegative;
  final String payRef;
  final String invoice;
  final String status;
  final String note;
  final Color bg;
  final Color fg;
  final Color statusBg;
  final Color statusFg;

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : 'C';

  String get amountFormatted {
    final prefix = isNegative ? '−' : '+';
    return '$prefix₹${amount.toStringAsFixed(2)}';
  }

  Color get amountColor =>
      isNegative ? AppColors.dangerText : AppColors.textPrimaryLight;
}

/// State controller managing financial analytics, MRR/ARR computations,
/// revenue trend charts, subscription lifecycle distribution, churn metrics,
/// gateway diagnostics, and high-impact transaction inspection.
class AnalyticsController extends GetxController {
  // ---------------------------------------------------------------------------
  // Reactive Filter & Navigation State
  // ---------------------------------------------------------------------------
  final RxString selectedRange = 'Last 30 Days'.obs;
  final RxString selectedCadence = 'Daily'.obs;
  final RxBool isExportMenuOpen = false.obs;
  final RxString noticeMessage = ''.obs;
  final Rxn<AnalyticsEventItem> selectedEvent = Rxn<AnalyticsEventItem>();
  final Rxn<AnalyticsRevenuePoint> hoveredPoint = Rxn<AnalyticsRevenuePoint>();

  // Available date range options
  final List<String> dateRangeOptions = const [
    'Last 7 Days',
    'Last 30 Days',
    'Last 90 Days',
    'This Month',
    'All Time',
  ];

  // Available revenue trend grouping cadences
  final List<String> cadenceOptions = const ['Daily', 'Monthly', 'Yearly'];

  // ---------------------------------------------------------------------------
  // Range Key Mapper
  // ---------------------------------------------------------------------------
  String get _rangeKey {
    switch (selectedRange.value) {
      case 'Last 7 Days':
        return '7d';
      case 'Last 90 Days':
        return '90d';
      case 'This Month':
        return 'month';
      case 'All Time':
        return 'all';
      case 'Last 30 Days':
      default:
        return '30d';
    }
  }

  // ---------------------------------------------------------------------------
  // Currency Formatting Helpers (Indian Numbering System)
  // ---------------------------------------------------------------------------
  String formatInr(double val, {bool showDecimals = false}) {
    if (showDecimals) {
      return '₹${val.toStringAsFixed(2)}';
    }
    final rounded = val.round();
    final s = rounded.toString();
    if (s.length <= 3) return '₹$s';
    final last3 = s.substring(s.length - 3);
    var remaining = s.substring(0, s.length - 3);
    final chunks = <String>[];
    while (remaining.length > 2) {
      chunks.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      chunks.insert(0, remaining);
    }
    return '₹${chunks.join(',')},$last3';
  }

  String formatCompactInr(double val) {
    if (val >= 10000000) {
      final cr = (val / 10000000);
      return '₹${cr.toStringAsFixed(cr >= 10 ? 0 : 1).replaceAll('.0', '')}Cr';
    }
    if (val >= 100000) {
      final l = (val / 100000);
      return '₹${l.toStringAsFixed(1).replaceAll('.0', '')}L';
    }
    if (val >= 1000) {
      return '₹${(val / 1000).round()}K';
    }
    return '₹${val.round()}';
  }

  // ---------------------------------------------------------------------------
  // KPI Metrics Calculation
  // ---------------------------------------------------------------------------
  List<AnalyticsKpiItem> get kpis {
    final key = _rangeKey;
    final r = _rangeDataMap[key]!;
    final gross = r.net + r.refunded;
    final successRate = (r.ok / r.attempts) * 100;
    final churnBad = r.churnPct > 5.0;
    final churnRed = r.churnPct > 8.0;

    return [
      AnalyticsKpiItem(
        label: 'Monthly Recurring Revenue',
        value: formatInr(totalMrr),
        sub: 'ARR ${formatInr(totalMrr * 12)}',
        badge: '↗ 7.1% MoM',
        bg: AppColors.successContainer,
        fg: AppColors.successText,
        icon: LucideIcons.trendingUp,
      ),
      AnalyticsKpiItem(
        label: 'Net Revenue · ${selectedRange.value.toLowerCase()}',
        value: formatInr(r.net),
        sub: '${formatInr(r.refunded)} refunded',
        badge: 'Gross ${formatCompactInr(gross)}',
        bg: AppColors.lightInputBackground,
        fg: AppColors.textSecondaryLight,
        icon: LucideIcons.indianRupee,
      ),
      AnalyticsKpiItem(
        label: 'Active Subscribers',
        value: totalSubscribers.toString(),
        sub: 'Paying active subscriptions',
        badge: '+$trialSubscribers in Free Trial',
        bg: AppColors.infoContainer,
        fg: AppColors.infoText,
        icon: LucideIcons.refreshCw,
      ),
      AnalyticsKpiItem(
        label: 'Customer Churn Rate',
        value: '${r.churnPct.toStringAsFixed(1)}%',
        sub: '${r.vol + r.inv} churned · ${selectedRange.value.toLowerCase()}',
        badge: churnRed
            ? 'Above 5% target'
            : (churnBad ? 'Watch · above 5%' : 'Healthy · under 5%'),
        bg: churnRed
            ? AppColors.dangerContainer
            : (churnBad
                  ? AppColors.warningContainer
                  : AppColors.successContainer),
        fg: churnRed
            ? AppColors.dangerText
            : (churnBad ? AppColors.warningText : AppColors.successText),
        icon: LucideIcons.trendingDown,
      ),
      AnalyticsKpiItem(
        label: 'Lost MRR',
        value: formatInr(r.lost),
        sub: 'Cancellations and expirations',
        badge: '${r.vol + r.inv} subscriptions',
        bg: AppColors.dangerContainer,
        fg: AppColors.dangerText,
        icon: LucideIcons.alertTriangle,
      ),
      AnalyticsKpiItem(
        label: 'Gateway Success Rate',
        value: '${successRate.toStringAsFixed(1)}%',
        sub: '${r.ok} of ${r.attempts} attempts settled',
        badge: successRate >= 95.0 ? 'Healthy' : 'Below 95%',
        bg: successRate >= 95.0
            ? AppColors.successContainer
            : AppColors.warningContainer,
        fg: successRate >= 95.0 ? AppColors.successText : AppColors.warningText,
        icon: LucideIcons.creditCard,
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Revenue Trend Chart Points
  // ---------------------------------------------------------------------------
  String get chartCaption {
    final cadence = selectedCadence.value;
    if (cadence == 'Daily') {
      final range = selectedRange.value;
      final span = (range == 'Last 90 Days' || range == 'All Time')
          ? 'most recent 30 days'
          : range.toLowerCase();
      return 'Daily net vs gross revenue · $span';
    }
    if (cadence == 'Monthly') {
      return 'Monthly net vs gross revenue · last 12 months';
    }
    return 'Yearly net vs gross revenue';
  }

  List<AnalyticsRevenuePoint> get revenuePoints {
    final cadence = selectedCadence.value;
    if (cadence == 'Daily') {
      return _generateDailyPoints();
    }
    if (cadence == 'Monthly') {
      return _monthlyPoints;
    }
    return _yearlyPoints;
  }

  double get maxChartGross {
    final pts = revenuePoints;
    if (pts.isEmpty) return 100000;
    return pts.map((p) => p.gross).reduce(math.max);
  }

  List<AnalyticsRevenuePoint> _generateDailyPoints() {
    final pts = <AnalyticsRevenuePoint>[];
    final count = _rangeKey == '7d' ? 7 : 30;

    for (int i = count - 1; i >= 0; i--) {
      final d = DateTime(2026, 10, 31).subtract(Duration(days: i));
      final k = count - 1 - i;
      final isWeekend =
          d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;
      final net =
          (45700.0 +
                  7200.0 * math.sin((k + 2) * 0.9) +
                  (isWeekend ? -9500.0 : 0.0) +
                  (k * 120.0))
              .clamp(12000.0, 180000.0);
      final gross = net * 1.019;
      final invCount = math.max(1, (gross / 1750.0).round());
      final dayStr = d.day.toString().padLeft(2, '0');
      final monthStr = d.month.toString().padLeft(2, '0');

      final label = (count <= 7 || k % 5 == 0) ? '$dayStr.$monthStr' : '';
      final fullDate = '$dayStr.$monthStr.${d.year}';

      pts.add(
        AnalyticsRevenuePoint(
          label: label,
          date: fullDate,
          net: net,
          gross: gross,
          invoicesCount: invCount,
        ),
      );
    }
    return pts;
  }

  final List<AnalyticsRevenuePoint> _monthlyPoints = const [
    AnalyticsRevenuePoint(
      label: 'Nov',
      date: 'Nov 2025',
      net: 520000,
      gross: 529880,
      invoicesCount: 302,
    ),
    AnalyticsRevenuePoint(
      label: 'Dec',
      date: 'Dec 2025',
      net: 565000,
      gross: 575735,
      invoicesCount: 328,
    ),
    AnalyticsRevenuePoint(
      label: 'Jan',
      date: 'Jan 2026',
      net: 620000,
      gross: 631780,
      invoicesCount: 361,
    ),
    AnalyticsRevenuePoint(
      label: 'Feb',
      date: 'Feb 2026',
      net: 690000,
      gross: 703110,
      invoicesCount: 401,
    ),
    AnalyticsRevenuePoint(
      label: 'Mar',
      date: 'Mar 2026',
      net: 770000,
      gross: 784630,
      invoicesCount: 448,
    ),
    AnalyticsRevenuePoint(
      label: 'Apr',
      date: 'Apr 2026',
      net: 860000,
      gross: 876340,
      invoicesCount: 501,
    ),
    AnalyticsRevenuePoint(
      label: 'May',
      date: 'May 2026',
      net: 950000,
      gross: 968050,
      invoicesCount: 553,
    ),
    AnalyticsRevenuePoint(
      label: 'Jun',
      date: 'Jun 2026',
      net: 1040000,
      gross: 1059760,
      invoicesCount: 605,
    ),
    AnalyticsRevenuePoint(
      label: 'Jul',
      date: 'Jul 2026',
      net: 1130000,
      gross: 1151470,
      invoicesCount: 658,
    ),
    AnalyticsRevenuePoint(
      label: 'Aug',
      date: 'Aug 2026',
      net: 1190000,
      gross: 1212610,
      invoicesCount: 693,
    ),
    AnalyticsRevenuePoint(
      label: 'Sep',
      date: 'Sep 2026',
      net: 1250000,
      gross: 1273750,
      invoicesCount: 728,
    ),
    AnalyticsRevenuePoint(
      label: 'Oct',
      date: 'Oct 2026',
      net: 1286300,
      gross: 1310740,
      invoicesCount: 749,
    ),
  ];

  final List<AnalyticsRevenuePoint> _yearlyPoints = const [
    AnalyticsRevenuePoint(
      label: '2024',
      date: '2024',
      net: 1260000,
      gross: 1283940,
      invoicesCount: 733,
    ),
    AnalyticsRevenuePoint(
      label: '2025',
      date: '2025',
      net: 4320000,
      gross: 4402080,
      invoicesCount: 2515,
    ),
    AnalyticsRevenuePoint(
      label: '2026 YTD',
      date: '2026 YTD',
      net: 9786000,
      gross: 9971934,
      invoicesCount: 5698,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Plan Mix Breakdown
  // ---------------------------------------------------------------------------
  int get totalSubscribers =>
      planTiers.fold(0, (sum, t) => sum + t.subscribers);

  double get totalMrr => planTiers.fold(0.0, (sum, t) => sum + t.mrr);

  final int trialSubscribers = 41;

  List<AnalyticsPlanMixTier> get planTiers {
    const raw = [
      ('Starter', 412, 499.0, AppColors.accentBlue),
      ('Growth', 398, 1499.0, AppColors.accentOrange),
      ('Enterprise', 122, 4999.0, AppColors.success),
    ];
    final sumSubs = raw.fold(0, (sum, t) => sum + t.$2);
    final sumMrr = raw.fold(0.0, (sum, t) => sum + t.$2 * t.$3);

    return raw.map((item) {
      final subs = item.$2;
      final price = item.$3;
      final mrr = subs * price;
      final sharePct = (subs / sumSubs) * 100;
      final mrrSharePct = (mrr / sumMrr) * 100;

      return AnalyticsPlanMixTier(
        name: item.$1,
        subscribers: subs,
        price: price,
        color: item.$4,
        sharePercentage: sharePct,
        shareText: '${sharePct.toStringAsFixed(1)}%',
        mrr: mrr,
        mrrShareText: '${mrrSharePct.toStringAsFixed(1)}%',
      );
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Subscription Status Lifecycle Distribution
  // ---------------------------------------------------------------------------
  int get totalStatusCount =>
      subscriptionStatuses.fold(0, (sum, s) => sum + s.count);

  List<AnalyticsSubscriptionStatus> get subscriptionStatuses {
    final raw = [
      (
        'Active',
        totalSubscribers,
        AppColors.successContainer,
        AppColors.successText,
        AppColors.successText,
      ),
      (
        'Trialing',
        trialSubscribers,
        AppColors.infoContainer,
        AppColors.infoText,
        AppColors.infoText,
      ),
      (
        'Past due',
        27,
        AppColors.warningContainer,
        AppColors.warningText,
        AppColors.warningText,
      ),
      (
        'Cancelled',
        96,
        AppColors.lightInputBackground,
        AppColors.textSecondaryLight,
        AppColors.textMutedLight,
      ),
      (
        'Expired',
        71,
        AppColors.badgeDarkBackground,
        AppColors.badgeDarkText,
        AppColors.badgeDarkBackground,
      ),
    ];
    final sumAll = raw.fold(0, (sum, item) => sum + item.$2);
    final maxVal = raw.map((item) => item.$2).reduce(math.max);

    return raw.map((item) {
      final count = item.$2;
      final pct = (count / sumAll) * 100;
      final ratio = count / maxVal;
      return AnalyticsSubscriptionStatus(
        label: item.$1,
        count: count,
        percentage: '${pct.toStringAsFixed(1)}%',
        barRatio: ratio,
        bg: item.$3,
        fg: item.$4,
        barColor: item.$5,
      );
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Churn & Net MRR Movement
  // ---------------------------------------------------------------------------
  int get voluntaryChurnCount => _rangeDataMap[_rangeKey]!.vol;
  int get involuntaryChurnCount => _rangeDataMap[_rangeKey]!.inv;
  int get totalChurnCount => voluntaryChurnCount + involuntaryChurnCount;
  double get churnPercentage => _rangeDataMap[_rangeKey]!.churnPct;

  double get voluntaryChurnRatio =>
      totalChurnCount == 0 ? 0.0 : voluntaryChurnCount / totalChurnCount;
  double get involuntaryChurnRatio =>
      totalChurnCount == 0 ? 0.0 : involuntaryChurnCount / totalChurnCount;

  List<AnalyticsMrrMovement> get mrrMovements {
    final r = _rangeDataMap[_rangeKey]!;
    final maxVal = math.max(math.max(r.newM, r.exp), math.max(r.contr, r.lost));

    return [
      AnalyticsMrrMovement(
        label: 'New MRR',
        valueFormatted: '+${formatInr(r.newM)}',
        ratio: r.newM / maxVal,
        color: AppColors.accentBlue,
      ),
      AnalyticsMrrMovement(
        label: 'Expansion',
        valueFormatted: '+${formatInr(r.exp)}',
        ratio: r.exp / maxVal,
        color: AppColors.accentBlue,
      ),
      AnalyticsMrrMovement(
        label: 'Contraction',
        valueFormatted: '−${formatInr(r.contr)}',
        ratio: r.contr / maxVal,
        color: AppColors.accentOrange,
      ),
      AnalyticsMrrMovement(
        label: 'Churned MRR',
        valueFormatted: '−${formatInr(r.lost)}',
        ratio: r.lost / maxVal,
        color: AppColors.accentOrange,
      ),
    ];
  }

  String get netNewMrrFormatted {
    final r = _rangeDataMap[_rangeKey]!;
    final net = r.newM + r.exp - r.contr - r.lost;
    final prefix = net >= 0 ? '+' : '−';
    return '$prefix${formatInr(net.abs())}';
  }

  // ---------------------------------------------------------------------------
  // Payment Gateway Health
  // ---------------------------------------------------------------------------
  int get gatewayAttempts => _rangeDataMap[_rangeKey]!.attempts;
  int get gatewaySettled => _rangeDataMap[_rangeKey]!.ok;
  int get gatewayFailed => gatewayAttempts - gatewaySettled;

  double get gatewaySettledRatio =>
      gatewayAttempts == 0 ? 0.0 : gatewaySettled / gatewayAttempts;
  double get gatewayFailedRatio =>
      gatewayAttempts == 0 ? 0.0 : gatewayFailed / gatewayAttempts;

  double get gatewaySuccessRate =>
      gatewayAttempts == 0 ? 0.0 : (gatewaySettled / gatewayAttempts) * 100;

  List<AnalyticsDeclineReason> get declineReasons {
    const raw = [
      ('Insufficient funds', 0.38),
      ('Expired card', 0.24),
      ('Authentication failed', 0.21),
      ('Bank declined', 0.11),
      ('Other', 0.06),
    ];
    final failed = gatewayFailed;
    return raw.map((item) {
      final count = (failed * item.$2).round();
      final pct = '${(item.$2 * 100).round()}%';
      final ratio = item.$2 / 0.38;
      return AnalyticsDeclineReason(
        label: item.$1,
        count: count,
        percentage: pct,
        ratio: ratio,
      );
    }).toList();
  }

  String get refundRatioFormatted {
    final r = _rangeDataMap[_rangeKey]!;
    final gross = r.net + r.refunded;
    if (gross == 0) return '0.0%';
    final pct = (r.refunded / gross) * 100;
    return '${pct.toStringAsFixed(1)}%';
  }

  // ---------------------------------------------------------------------------
  // Recent High-Impact Events Ledger
  // ---------------------------------------------------------------------------
  final List<AnalyticsEventItem> recentEvents = const [
    AnalyticsEventItem(
      type: 'New activation',
      name: 'Aarav Mehta',
      plan: 'Enterprise Plan',
      date: '24.10.2026',
      amount: 5898.82,
      isNegative: false,
      payRef: 'pay_PkX1cDq8Zr',
      invoice: 'INV-20261024-1042',
      status: 'SUCCESS',
      note: 'Verified via signature',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
      statusBg: AppColors.successContainer,
      statusFg: AppColors.successText,
    ),
    AnalyticsEventItem(
      type: 'Renewal',
      name: 'Diya Rao',
      plan: 'Growth Plan',
      date: '22.10.2026',
      amount: 1768.82,
      isNegative: false,
      payRef: 'pay_Ojm9uEv2Lt',
      invoice: 'INV-20261022-1041',
      status: 'SUCCESS',
      note: 'Recurring period renewed',
      bg: AppColors.infoContainer,
      fg: AppColors.infoText,
      statusBg: AppColors.successContainer,
      statusFg: AppColors.successText,
    ),
    AnalyticsEventItem(
      type: 'Refund',
      name: 'Arjun Patel',
      plan: 'Growth Plan',
      date: '14.10.2026',
      amount: 500.00,
      isNegative: true,
      payRef: 'pay_Nhg2tWs6Kd',
      invoice: 'INV-20261012-1034',
      status: 'PARTIALLY REFUNDED',
      note: 'Partial compensation',
      bg: AppColors.badgeDarkBackground,
      fg: AppColors.badgeDarkText,
      statusBg: AppColors.infoContainer,
      statusFg: AppColors.infoText,
    ),
    AnalyticsEventItem(
      type: 'Upgrade proration',
      name: 'Arjun Patel',
      plan: 'Growth Plan',
      date: '12.10.2026',
      amount: 1475.00,
      isNegative: false,
      payRef: 'pay_Nhg2tWs6Kd',
      invoice: 'INV-20261012-1034',
      status: 'SUCCESS',
      note: 'Immediate plan upgrade',
      bg: AppColors.infoContainer,
      fg: AppColors.infoText,
      statusBg: AppColors.successContainer,
      statusFg: AppColors.successText,
    ),
    AnalyticsEventItem(
      type: 'Payment failed',
      name: 'Rahul Verma',
      plan: 'Growth Plan',
      date: '08.10.2026',
      amount: 1768.82,
      isNegative: false,
      payRef: 'pay_Idc3lGq5Fr',
      invoice: 'INV-20261008-1031',
      status: 'FAILED',
      note: 'Card declined by the issuing bank',
      bg: AppColors.dangerContainer,
      fg: AppColors.dangerText,
      statusBg: AppColors.dangerContainer,
      statusFg: AppColors.dangerText,
    ),
    AnalyticsEventItem(
      type: 'New activation',
      name: 'Vikram Singh',
      plan: 'Growth Plan',
      date: '05.10.2026',
      amount: 1768.82,
      isNegative: false,
      payRef: 'pay_Lfe6oKx9Vn',
      invoice: 'INV-20261005-1029',
      status: 'SUCCESS',
      note: 'Verified via webhook',
      bg: AppColors.successContainer,
      fg: AppColors.successText,
      statusBg: AppColors.successContainer,
      statusFg: AppColors.successText,
    ),
    AnalyticsEventItem(
      type: 'Refund',
      name: 'Neha Joshi',
      plan: 'Starter Plan',
      date: '03.10.2026',
      amount: 588.82,
      isNegative: true,
      payRef: 'pay_Kde5nJy1Qp',
      invoice: 'INV-20261003-1027',
      status: 'REFUNDED',
      note: 'Full refund, subscription cancelled',
      bg: AppColors.badgeDarkBackground,
      fg: AppColors.badgeDarkText,
      statusBg: AppColors.badgeDarkBackground,
      statusFg: AppColors.badgeDarkText,
    ),
  ];

  // ---------------------------------------------------------------------------
  // Range Benchmark Map
  // ---------------------------------------------------------------------------
  final Map<String, _RangeData> _rangeDataMap = const {
    '7d': _RangeData(
      label: 'Last 7 days',
      net: 318900,
      refunded: 6200,
      churnPct: 0.9,
      vol: 5,
      inv: 3,
      lost: 12400,
      newM: 31200,
      exp: 9800,
      contr: 4100,
      attempts: 326,
      ok: 306,
    ),
    '30d': _RangeData(
      label: 'Last 30 days',
      net: 1372400,
      refunded: 26800,
      churnPct: 3.8,
      vol: 22,
      inv: 14,
      lost: 53700,
      newM: 124600,
      exp: 41200,
      contr: 18400,
      attempts: 1412,
      ok: 1330,
    ),
    '90d': _RangeData(
      label: 'Last 90 days',
      net: 4105600,
      refunded: 83900,
      churnPct: 9.6,
      vol: 61,
      inv: 30,
      lost: 147300,
      newM: 362400,
      exp: 118900,
      contr: 52300,
      attempts: 4210,
      ok: 3984,
    ),
    'month': _RangeData(
      label: 'This month',
      net: 1286300,
      refunded: 24100,
      churnPct: 3.5,
      vol: 20,
      inv: 13,
      lost: 49800,
      newM: 119800,
      exp: 39500,
      contr: 17200,
      attempts: 1386,
      ok: 1303,
    ),
    'all': _RangeData(
      label: 'All time',
      net: 15366000,
      refunded: 231700,
      churnPct: 14.2,
      vol: 96,
      inv: 71,
      lost: 1060000,
      newM: 2070000,
      exp: 610000,
      contr: 208000,
      attempts: 14820,
      ok: 13801,
    ),
  };

  // ---------------------------------------------------------------------------
  // Action Handlers
  // ---------------------------------------------------------------------------
  void onDateRange(String range) {
    selectedRange.value = range;
  }

  void onCadence(String cadence) {
    selectedCadence.value = cadence;
  }

  void toggleExportMenu() {
    isExportMenuOpen.value = !isExportMenuOpen.value;
  }

  void exportCsv() {
    isExportMenuOpen.value = false;
    final msg =
        'Preparing CSV analytics report for ${selectedRange.value.toLowerCase()}.';
    noticeMessage.value = msg;
    CustomSnackbar.showInfo(message: msg);
  }

  void exportPdf() {
    isExportMenuOpen.value = false;
    final msg =
        'Preparing PDF executive summary report for ${selectedRange.value.toLowerCase()}.';
    noticeMessage.value = msg;
    CustomSnackbar.showInfo(message: msg);
  }

  void openEvent(AnalyticsEventItem event) {
    selectedEvent.value = event;
  }

  void closeEvent() {
    selectedEvent.value = null;
  }

  void dismissNotice() {
    noticeMessage.value = '';
  }
}

class _RangeData {
  const _RangeData({
    required this.label,
    required this.net,
    required this.refunded,
    required this.churnPct,
    required this.vol,
    required this.inv,
    required this.lost,
    required this.newM,
    required this.exp,
    required this.contr,
    required this.attempts,
    required this.ok,
  });

  final String label;
  final double net;
  final double refunded;
  final double churnPct;
  final int vol;
  final int inv;
  final double lost;
  final double newM;
  final double exp;
  final double contr;
  final int attempts;
  final int ok;
}
