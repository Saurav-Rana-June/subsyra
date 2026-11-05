import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/app_colors.dart';

part 'dashboard_dto.g.dart';

/// Customer summary hero DTO populated when role is CUSTOMER.
@JsonSerializable(fieldRename: FieldRename.snake)
class CustomerHeroDto {
  final String planName;
  final String status;
  final DateTime? nextBillingDate;
  final int nextBillingAmount;
  final String currency;
  final String paymentMethod;

  CustomerHeroDto({
    required this.planName,
    required this.status,
    this.nextBillingDate,
    required this.nextBillingAmount,
    this.currency = 'INR',
    this.paymentMethod = 'Razorpay',
  });

  factory CustomerHeroDto.fromJson(Map<String, dynamic> json) =>
      _$CustomerHeroDtoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerHeroDtoToJson(this);

  /// Human-readable currency amount in Rupees (divided by 100)
  String get formattedAmount {
    final double rupees = nextBillingAmount / 100.0;
    return '₹${rupees.toStringAsFixed(2)}';
  }

  /// Formatted next billing date string (DD.MM.YYYY)
  String get formattedDate {
    if (nextBillingDate == null) return 'N/A';
    final d = nextBillingDate!.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$day.$month.$year';
  }

  /// Full formatted billing subtitle line: "Next billing · 24.11.2026 · ₹1,768.82 (via Razorpay)"
  String get billingSubtitle {
    return 'Next billing · $formattedDate · $formattedAmount (via $paymentMethod)';
  }

  /// Status badge background color
  Color get statusBg {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return AppColors.successContainer;
      case 'TRIALING':
        return AppColors.infoContainer;
      case 'PAST_DUE':
      case 'CANCELLED':
        return AppColors.dangerContainer;
      default:
        return AppColors.lightInputBackground;
    }
  }

  /// Status badge text color
  Color get statusFg {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return AppColors.successText;
      case 'TRIALING':
        return AppColors.infoText;
      case 'PAST_DUE':
      case 'CANCELLED':
        return AppColors.dangerText;
      default:
        return AppColors.textSecondaryLight;
    }
  }
}

/// Executive KPI metric card DTO.
@JsonSerializable(fieldRename: FieldRename.snake)
class KpiMetricDto {
  final String id;
  final String title;
  final String mainValue;
  final String? subValue;
  final String badgeText;
  final String badgeType;
  final String icon;

  KpiMetricDto({
    required this.id,
    required this.title,
    required this.mainValue,
    this.subValue,
    required this.badgeText,
    this.badgeType = 'success',
    required this.icon,
  });

  factory KpiMetricDto.fromJson(Map<String, dynamic> json) =>
      _$KpiMetricDtoFromJson(json);

  Map<String, dynamic> toJson() => _$KpiMetricDtoToJson(this);

  /// Maps string icon key to Lucide icon data
  IconData get iconData {
    switch (icon) {
      case 'bar_chart':
      case 'barChart2':
        return LucideIcons.barChart2;
      case 'refresh_cw':
      case 'refreshCw':
        return LucideIcons.refreshCw;
      case 'trending_up':
      case 'trendingUp':
        return LucideIcons.trendingUp;
      case 'file_text':
      case 'fileText':
        return LucideIcons.fileText;
      default:
        return LucideIcons.activity;
    }
  }

  /// Badge container background color
  Color get badgeBg {
    switch (badgeType) {
      case 'danger':
        return AppColors.dangerContainer;
      case 'info':
        return AppColors.infoContainer;
      case 'warning':
        return AppColors.warningContainer;
      case 'neutral':
        return AppColors.lightInputBackground;
      case 'success':
      default:
        return AppColors.successContainer;
    }
  }

  /// Badge text/foreground color
  Color get badgeFg {
    switch (badgeType) {
      case 'danger':
        return AppColors.dangerText;
      case 'info':
        return AppColors.infoText;
      case 'warning':
        return AppColors.warningText;
      case 'neutral':
        return AppColors.textSecondaryLight;
      case 'success':
      default:
        return AppColors.successText;
    }
  }
}

/// Single subscription table row DTO.
@JsonSerializable(fieldRename: FieldRename.snake)
class SubscriptionRowDto {
  final int id;
  final String customerName;
  final String? customerEmail;
  final String? planName;
  final DateTime? renewalDate;
  final String status;
  final int? priceAmount;

  SubscriptionRowDto({
    required this.id,
    required this.customerName,
    this.customerEmail,
    this.planName,
    this.renewalDate,
    required this.status,
    this.priceAmount,
  });

  factory SubscriptionRowDto.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionRowDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionRowDtoToJson(this);

  /// Formatted date string (DD.MM.YYYY)
  String get formattedDate {
    if (renewalDate == null) return 'N/A';
    final d = renewalDate!.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final year = d.year.toString();
    return '$day.$month.$year';
  }

  /// Status badge display label
  String get displayStatus {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return 'Active';
      case 'TRIALING':
        return 'Trialing';
      case 'PAST_DUE':
        return 'Past Due';
      case 'CANCELLED':
        return 'Cancelled';
      case 'EXPIRED':
        return 'Expired';
      case 'PENDING_PAYMENT':
        return 'Pending';
      default:
        return status;
    }
  }

  /// Status badge background color
  Color get statusBg {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return AppColors.successContainer;
      case 'TRIALING':
        return AppColors.infoContainer;
      case 'PAST_DUE':
      case 'CANCELLED':
        return AppColors.dangerContainer;
      case 'PENDING_PAYMENT':
        return AppColors.warningContainer;
      case 'EXPIRED':
      default:
        return AppColors.lightInputBackground;
    }
  }

  /// Status badge text color
  Color get statusFg {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return AppColors.successText;
      case 'TRIALING':
        return AppColors.infoText;
      case 'PAST_DUE':
      case 'CANCELLED':
        return AppColors.dangerText;
      case 'PENDING_PAYMENT':
        return AppColors.warningText;
      case 'EXPIRED':
      default:
        return AppColors.textSecondaryLight;
    }
  }
}

/// Subscription summary card DTO.
@JsonSerializable(fieldRename: FieldRename.snake)
class SubscriptionSummaryDto {
  final List<String> planOptions;
  final String selectedPlan;
  final List<SubscriptionRowDto> rows;

  SubscriptionSummaryDto({
    required this.planOptions,
    this.selectedPlan = 'Plan',
    this.rows = const [],
  });

  factory SubscriptionSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionSummaryDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionSummaryDtoToJson(this);
}

/// Single column bar in subscription status chart.
@JsonSerializable(fieldRename: FieldRename.snake)
class StatusBarDto {
  final String label;
  final int count;
  final String percentage;
  final double heightFactor;

  StatusBarDto({
    required this.label,
    required this.count,
    required this.percentage,
    required this.heightFactor,
  });

  factory StatusBarDto.fromJson(Map<String, dynamic> json) =>
      _$StatusBarDtoFromJson(json);

  Map<String, dynamic> toJson() => _$StatusBarDtoToJson(this);
}

/// Subscription status chart dataset DTO.
@JsonSerializable(fieldRename: FieldRename.snake)
class SubscriptionStatusChartDto {
  final List<String> statusOptions;
  final List<StatusBarDto> bars;
  final List<String> yAxisLabels;

  SubscriptionStatusChartDto({
    required this.statusOptions,
    this.bars = const [],
    this.yAxisLabels = const ['100', '80', '60', '40', '20', '0'],
  });

  factory SubscriptionStatusChartDto.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionStatusChartDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionStatusChartDtoToJson(this);
}

/// Main unified Dashboard payload DTO.
@JsonSerializable(fieldRename: FieldRename.snake)
class DashboardDataDto {
  final String role;
  final CustomerHeroDto? customerHero;
  final String selectedPeriod;
  final List<String> periodOptions;
  final List<KpiMetricDto> kpiMetrics;
  final SubscriptionSummaryDto subscriptionSummary;
  final SubscriptionStatusChartDto subscriptionStatusChart;

  DashboardDataDto({
    required this.role,
    this.customerHero,
    this.selectedPeriod = 'Last 30 Days',
    this.periodOptions = const [
      'Last 7 Days',
      'Last 30 Days',
      'Last 90 Days',
      'This Year',
      'All Time',
    ],
    this.kpiMetrics = const [],
    required this.subscriptionSummary,
    required this.subscriptionStatusChart,
  });

  factory DashboardDataDto.fromJson(Map<String, dynamic> json) =>
      _$DashboardDataDtoFromJson(json);

  Map<String, dynamic> toJson() => _$DashboardDataDtoToJson(this);
}
