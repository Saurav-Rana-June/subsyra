// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerHeroDto _$CustomerHeroDtoFromJson(Map<String, dynamic> json) =>
    CustomerHeroDto(
      planName: json['plan_name'] as String,
      status: json['status'] as String,
      nextBillingDate: json['next_billing_date'] == null
          ? null
          : DateTime.parse(json['next_billing_date'] as String),
      nextBillingAmount: (json['next_billing_amount'] as num).toInt(),
      currency: json['currency'] as String? ?? 'INR',
      paymentMethod: json['payment_method'] as String? ?? 'Razorpay',
    );

Map<String, dynamic> _$CustomerHeroDtoToJson(CustomerHeroDto instance) =>
    <String, dynamic>{
      'plan_name': instance.planName,
      'status': instance.status,
      'next_billing_date': instance.nextBillingDate?.toIso8601String(),
      'next_billing_amount': instance.nextBillingAmount,
      'currency': instance.currency,
      'payment_method': instance.paymentMethod,
    };

KpiMetricDto _$KpiMetricDtoFromJson(Map<String, dynamic> json) => KpiMetricDto(
  id: json['id'] as String,
  title: json['title'] as String,
  mainValue: json['main_value'] as String,
  subValue: json['sub_value'] as String?,
  badgeText: json['badge_text'] as String,
  badgeType: json['badge_type'] as String? ?? 'success',
  icon: json['icon'] as String,
);

Map<String, dynamic> _$KpiMetricDtoToJson(KpiMetricDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'main_value': instance.mainValue,
      'sub_value': instance.subValue,
      'badge_text': instance.badgeText,
      'badge_type': instance.badgeType,
      'icon': instance.icon,
    };

SubscriptionRowDto _$SubscriptionRowDtoFromJson(Map<String, dynamic> json) =>
    SubscriptionRowDto(
      id: (json['id'] as num).toInt(),
      customerName: json['customer_name'] as String,
      customerEmail: json['customer_email'] as String?,
      planName: json['plan_name'] as String?,
      renewalDate: json['renewal_date'] == null
          ? null
          : DateTime.parse(json['renewal_date'] as String),
      status: json['status'] as String,
      priceAmount: (json['price_amount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SubscriptionRowDtoToJson(SubscriptionRowDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customer_name': instance.customerName,
      'customer_email': instance.customerEmail,
      'plan_name': instance.planName,
      'renewal_date': instance.renewalDate?.toIso8601String(),
      'status': instance.status,
      'price_amount': instance.priceAmount,
    };

SubscriptionSummaryDto _$SubscriptionSummaryDtoFromJson(
  Map<String, dynamic> json,
) => SubscriptionSummaryDto(
  planOptions: (json['plan_options'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  selectedPlan: json['selected_plan'] as String? ?? 'Plan',
  rows:
      (json['rows'] as List<dynamic>?)
          ?.map((e) => SubscriptionRowDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$SubscriptionSummaryDtoToJson(
  SubscriptionSummaryDto instance,
) => <String, dynamic>{
  'plan_options': instance.planOptions,
  'selected_plan': instance.selectedPlan,
  'rows': instance.rows,
};

StatusBarDto _$StatusBarDtoFromJson(Map<String, dynamic> json) => StatusBarDto(
  label: json['label'] as String,
  count: (json['count'] as num).toInt(),
  percentage: json['percentage'] as String,
  heightFactor: (json['height_factor'] as num).toDouble(),
);

Map<String, dynamic> _$StatusBarDtoToJson(StatusBarDto instance) =>
    <String, dynamic>{
      'label': instance.label,
      'count': instance.count,
      'percentage': instance.percentage,
      'height_factor': instance.heightFactor,
    };

SubscriptionStatusChartDto _$SubscriptionStatusChartDtoFromJson(
  Map<String, dynamic> json,
) => SubscriptionStatusChartDto(
  statusOptions: (json['status_options'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  bars:
      (json['bars'] as List<dynamic>?)
          ?.map((e) => StatusBarDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  yAxisLabels:
      (json['y_axis_labels'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const ['100', '80', '60', '40', '20', '0'],
);

Map<String, dynamic> _$SubscriptionStatusChartDtoToJson(
  SubscriptionStatusChartDto instance,
) => <String, dynamic>{
  'status_options': instance.statusOptions,
  'bars': instance.bars,
  'y_axis_labels': instance.yAxisLabels,
};

DashboardDataDto _$DashboardDataDtoFromJson(Map<String, dynamic> json) =>
    DashboardDataDto(
      role: json['role'] as String,
      customerHero: json['customer_hero'] == null
          ? null
          : CustomerHeroDto.fromJson(
              json['customer_hero'] as Map<String, dynamic>,
            ),
      selectedPeriod: json['selected_period'] as String? ?? 'Last 30 Days',
      periodOptions:
          (json['period_options'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [
            'Last 7 Days',
            'Last 30 Days',
            'Last 90 Days',
            'This Year',
            'All Time',
          ],
      kpiMetrics:
          (json['kpi_metrics'] as List<dynamic>?)
              ?.map((e) => KpiMetricDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      subscriptionSummary: SubscriptionSummaryDto.fromJson(
        json['subscription_summary'] as Map<String, dynamic>,
      ),
      subscriptionStatusChart: SubscriptionStatusChartDto.fromJson(
        json['subscription_status_chart'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$DashboardDataDtoToJson(DashboardDataDto instance) =>
    <String, dynamic>{
      'role': instance.role,
      'customer_hero': instance.customerHero,
      'selected_period': instance.selectedPeriod,
      'period_options': instance.periodOptions,
      'kpi_metrics': instance.kpiMetrics,
      'subscription_summary': instance.subscriptionSummary,
      'subscription_status_chart': instance.subscriptionStatusChart,
    };
