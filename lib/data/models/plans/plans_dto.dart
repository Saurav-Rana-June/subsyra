import 'package:json_annotation/json_annotation.dart';
import 'package:subsyra/data/models/auth/user_model.dart';

part 'plans_dto.g.dart';

/// Data Transfer Object representing a pricing plan tier.
@JsonSerializable()
class PlanPricingDto {
  const PlanPricingDto({
    required this.id,
    required this.name,
    this.description,
    required this.priceAmount,
    this.currency = 'INR',
    required this.billingInterval,
    this.intervalCount = 1,
    this.features,
    this.isActive = true,
    this.trialPeriodDays = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory PlanPricingDto.fromJson(Map<String, dynamic> json) =>
      _$PlanPricingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PlanPricingDtoToJson(this);

  final int id;
  final String name;
  final String? description;

  @JsonKey(name: 'price_amount')
  final int priceAmount;

  final String currency;

  @JsonKey(name: 'billing_interval')
  final String billingInterval;

  @JsonKey(name: 'interval_count')
  final int intervalCount;

  final Map<String, dynamic>? features;

  @JsonKey(name: 'is_active')
  final bool isActive;

  @JsonKey(name: 'trial_period_days')
  final int trialPeriodDays;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
}

/// Data Transfer Object representing a user subscription.
@JsonSerializable()
class SubscriptionDto {
  const SubscriptionDto({
    required this.id,
    required this.userId,
    required this.planId,
    required this.status,
    required this.priceAmount,
    this.currency = 'INR',
    required this.billingInterval,
    this.intervalCount = 1,
    this.currentPeriodStart,
    this.currentPeriodEnd,
    this.cancelAtPeriodEnd = false,
    this.cancelledAt,
    this.trialStart,
    this.trialEnd,
    this.pendingPlanId,
    this.gracePeriodEnd,
    this.renewalRetryCount = 0,
    this.createdAt,
    this.updatedAt,
    this.plan,
    this.pendingPlan,
    this.user,
  });

  factory SubscriptionDto.fromJson(Map<String, dynamic> json) =>
      _$SubscriptionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionDtoToJson(this);

  final int id;

  @JsonKey(name: 'user_id')
  final int userId;

  @JsonKey(name: 'plan_id')
  final int planId;

  final String status;

  @JsonKey(name: 'price_amount')
  final int priceAmount;

  final String currency;

  @JsonKey(name: 'billing_interval')
  final String billingInterval;

  @JsonKey(name: 'interval_count')
  final int intervalCount;

  @JsonKey(name: 'current_period_start')
  final DateTime? currentPeriodStart;

  @JsonKey(name: 'current_period_end')
  final DateTime? currentPeriodEnd;

  @JsonKey(name: 'cancel_at_period_end')
  final bool cancelAtPeriodEnd;

  @JsonKey(name: 'cancelled_at')
  final DateTime? cancelledAt;

  @JsonKey(name: 'trial_start')
  final DateTime? trialStart;

  @JsonKey(name: 'trial_end')
  final DateTime? trialEnd;

  @JsonKey(name: 'pending_plan_id')
  final int? pendingPlanId;

  @JsonKey(name: 'grace_period_end')
  final DateTime? gracePeriodEnd;

  @JsonKey(name: 'renewal_retry_count')
  final int renewalRetryCount;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  final PlanPricingDto? plan;

  @JsonKey(name: 'pending_plan')
  final PlanPricingDto? pendingPlan;

  final UserModel? user;
}

/// Data Transfer Object representing the calculated proration preview for a plan switch.
@JsonSerializable()
class ProrationPreviewDto {
  const ProrationPreviewDto({
    required this.subscriptionId,
    required this.currentPlanId,
    required this.currentPlanName,
    required this.currentPlanPrice,
    required this.newPlanId,
    required this.newPlanName,
    required this.newPlanPrice,
    required this.changeType,
    required this.effectiveImmediately,
    required this.daysRemainingInPeriod,
    required this.totalDaysInPeriod,
    required this.unusedCredit,
    required this.newPlanCharge,
    required this.netAmountDue,
    this.currency = 'INR',
    this.effectiveDate,
  });

  factory ProrationPreviewDto.fromJson(Map<String, dynamic> json) =>
      _$ProrationPreviewDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ProrationPreviewDtoToJson(this);

  @JsonKey(name: 'subscription_id')
  final int subscriptionId;

  @JsonKey(name: 'current_plan_id')
  final int currentPlanId;

  @JsonKey(name: 'current_plan_name')
  final String currentPlanName;

  @JsonKey(name: 'current_plan_price')
  final int currentPlanPrice;

  @JsonKey(name: 'new_plan_id')
  final int newPlanId;

  @JsonKey(name: 'new_plan_name')
  final String newPlanName;

  @JsonKey(name: 'new_plan_price')
  final int newPlanPrice;

  @JsonKey(name: 'change_type')
  final String changeType;

  @JsonKey(name: 'effective_immediately')
  final bool effectiveImmediately;

  @JsonKey(name: 'days_remaining_in_period')
  final int daysRemainingInPeriod;

  @JsonKey(name: 'total_days_in_period')
  final int totalDaysInPeriod;

  @JsonKey(name: 'unused_credit')
  final int unusedCredit;

  @JsonKey(name: 'new_plan_charge')
  final int newPlanCharge;

  @JsonKey(name: 'net_amount_due')
  final int netAmountDue;

  final String currency;

  @JsonKey(name: 'effective_date')
  final DateTime? effectiveDate;
}

/// Request payload for submitting an enterprise contact sales inquiry.
@JsonSerializable()
class EnterpriseInquiryRequestDto {
  const EnterpriseInquiryRequestDto({
    required this.fullName,
    required this.email,
    this.companyName,
    this.monthlyVolume,
    this.message,
  });

  factory EnterpriseInquiryRequestDto.fromJson(Map<String, dynamic> json) =>
      _$EnterpriseInquiryRequestDtoFromJson(json);

  Map<String, dynamic> toJson() => _$EnterpriseInquiryRequestDtoToJson(this);

  @JsonKey(name: 'full_name')
  final String fullName;

  final String email;

  @JsonKey(name: 'company_name')
  final String? companyName;

  @JsonKey(name: 'monthly_volume')
  final String? monthlyVolume;

  final String? message;
}

/// Response payload from enterprise inquiry submission.
@JsonSerializable()
class EnterpriseInquiryResponseDto {
  const EnterpriseInquiryResponseDto({
    required this.id,
    required this.fullName,
    required this.email,
    this.companyName,
    this.monthlyVolume,
    this.message,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory EnterpriseInquiryResponseDto.fromJson(Map<String, dynamic> json) =>
      _$EnterpriseInquiryResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$EnterpriseInquiryResponseDtoToJson(this);

  final int id;

  @JsonKey(name: 'full_name')
  final String fullName;

  final String email;

  @JsonKey(name: 'company_name')
  final String? companyName;

  @JsonKey(name: 'monthly_volume')
  final String? monthlyVolume;

  final String? message;

  final String status;

  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;
}

