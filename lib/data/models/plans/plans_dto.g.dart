// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plans_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlanPricingDto _$PlanPricingDtoFromJson(Map<String, dynamic> json) =>
    PlanPricingDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      description: json['description'] as String?,
      priceAmount: (json['price_amount'] as num).toInt(),
      currency: json['currency'] as String? ?? 'INR',
      billingInterval: json['billing_interval'] as String,
      intervalCount: (json['interval_count'] as num?)?.toInt() ?? 1,
      features: json['features'] as Map<String, dynamic>?,
      isActive: json['is_active'] as bool? ?? true,
      trialPeriodDays: (json['trial_period_days'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$PlanPricingDtoToJson(PlanPricingDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'price_amount': instance.priceAmount,
      'currency': instance.currency,
      'billing_interval': instance.billingInterval,
      'interval_count': instance.intervalCount,
      'features': instance.features,
      'is_active': instance.isActive,
      'trial_period_days': instance.trialPeriodDays,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

SubscriptionDto _$SubscriptionDtoFromJson(Map<String, dynamic> json) =>
    SubscriptionDto(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      planId: (json['plan_id'] as num).toInt(),
      status: json['status'] as String,
      priceAmount: (json['price_amount'] as num).toInt(),
      currency: json['currency'] as String? ?? 'INR',
      billingInterval: json['billing_interval'] as String,
      intervalCount: (json['interval_count'] as num?)?.toInt() ?? 1,
      currentPeriodStart: json['current_period_start'] == null
          ? null
          : DateTime.parse(json['current_period_start'] as String),
      currentPeriodEnd: json['current_period_end'] == null
          ? null
          : DateTime.parse(json['current_period_end'] as String),
      cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
      cancelledAt: json['cancelled_at'] == null
          ? null
          : DateTime.parse(json['cancelled_at'] as String),
      trialStart: json['trial_start'] == null
          ? null
          : DateTime.parse(json['trial_start'] as String),
      trialEnd: json['trial_end'] == null
          ? null
          : DateTime.parse(json['trial_end'] as String),
      pendingPlanId: (json['pending_plan_id'] as num?)?.toInt(),
      gracePeriodEnd: json['grace_period_end'] == null
          ? null
          : DateTime.parse(json['grace_period_end'] as String),
      renewalRetryCount: (json['renewal_retry_count'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      plan: json['plan'] == null
          ? null
          : PlanPricingDto.fromJson(json['plan'] as Map<String, dynamic>),
      pendingPlan: json['pending_plan'] == null
          ? null
          : PlanPricingDto.fromJson(
              json['pending_plan'] as Map<String, dynamic>,
            ),
      user: json['user'] == null
          ? null
          : UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SubscriptionDtoToJson(SubscriptionDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'plan_id': instance.planId,
      'status': instance.status,
      'price_amount': instance.priceAmount,
      'currency': instance.currency,
      'billing_interval': instance.billingInterval,
      'interval_count': instance.intervalCount,
      'current_period_start': instance.currentPeriodStart?.toIso8601String(),
      'current_period_end': instance.currentPeriodEnd?.toIso8601String(),
      'cancel_at_period_end': instance.cancelAtPeriodEnd,
      'cancelled_at': instance.cancelledAt?.toIso8601String(),
      'trial_start': instance.trialStart?.toIso8601String(),
      'trial_end': instance.trialEnd?.toIso8601String(),
      'pending_plan_id': instance.pendingPlanId,
      'grace_period_end': instance.gracePeriodEnd?.toIso8601String(),
      'renewal_retry_count': instance.renewalRetryCount,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'plan': instance.plan,
      'pending_plan': instance.pendingPlan,
      'user': instance.user?.toJson(),
    };

ProrationPreviewDto _$ProrationPreviewDtoFromJson(Map<String, dynamic> json) =>
    ProrationPreviewDto(
      subscriptionId: (json['subscription_id'] as num).toInt(),
      currentPlanId: (json['current_plan_id'] as num).toInt(),
      currentPlanName: json['current_plan_name'] as String,
      currentPlanPrice: (json['current_plan_price'] as num).toInt(),
      newPlanId: (json['new_plan_id'] as num).toInt(),
      newPlanName: json['new_plan_name'] as String,
      newPlanPrice: (json['new_plan_price'] as num).toInt(),
      changeType: json['change_type'] as String,
      effectiveImmediately: json['effective_immediately'] as bool,
      daysRemainingInPeriod: (json['days_remaining_in_period'] as num).toInt(),
      totalDaysInPeriod: (json['total_days_in_period'] as num).toInt(),
      unusedCredit: (json['unused_credit'] as num).toInt(),
      newPlanCharge: (json['new_plan_charge'] as num).toInt(),
      netAmountDue: (json['net_amount_due'] as num).toInt(),
      currency: json['currency'] as String? ?? 'INR',
      effectiveDate: json['effective_date'] == null
          ? null
          : DateTime.parse(json['effective_date'] as String),
    );

Map<String, dynamic> _$ProrationPreviewDtoToJson(
  ProrationPreviewDto instance,
) => <String, dynamic>{
  'subscription_id': instance.subscriptionId,
  'current_plan_id': instance.currentPlanId,
  'current_plan_name': instance.currentPlanName,
  'current_plan_price': instance.currentPlanPrice,
  'new_plan_id': instance.newPlanId,
  'new_plan_name': instance.newPlanName,
  'new_plan_price': instance.newPlanPrice,
  'change_type': instance.changeType,
  'effective_immediately': instance.effectiveImmediately,
  'days_remaining_in_period': instance.daysRemainingInPeriod,
  'total_days_in_period': instance.totalDaysInPeriod,
  'unused_credit': instance.unusedCredit,
  'new_plan_charge': instance.newPlanCharge,
  'net_amount_due': instance.netAmountDue,
  'currency': instance.currency,
  'effective_date': instance.effectiveDate?.toIso8601String(),
};

EnterpriseInquiryRequestDto _$EnterpriseInquiryRequestDtoFromJson(
  Map<String, dynamic> json,
) => EnterpriseInquiryRequestDto(
  fullName: json['full_name'] as String,
  email: json['email'] as String,
  companyName: json['company_name'] as String?,
  monthlyVolume: json['monthly_volume'] as String?,
  message: json['message'] as String?,
);

Map<String, dynamic> _$EnterpriseInquiryRequestDtoToJson(
  EnterpriseInquiryRequestDto instance,
) => <String, dynamic>{
  'full_name': instance.fullName,
  'email': instance.email,
  'company_name': instance.companyName,
  'monthly_volume': instance.monthlyVolume,
  'message': instance.message,
};

EnterpriseInquiryResponseDto _$EnterpriseInquiryResponseDtoFromJson(
  Map<String, dynamic> json,
) => EnterpriseInquiryResponseDto(
  id: (json['id'] as num).toInt(),
  fullName: json['full_name'] as String,
  email: json['email'] as String,
  companyName: json['company_name'] as String?,
  monthlyVolume: json['monthly_volume'] as String?,
  message: json['message'] as String?,
  status: json['status'] as String,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$EnterpriseInquiryResponseDtoToJson(
  EnterpriseInquiryResponseDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'full_name': instance.fullName,
  'email': instance.email,
  'company_name': instance.companyName,
  'monthly_volume': instance.monthlyVolume,
  'message': instance.message,
  'status': instance.status,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
};
