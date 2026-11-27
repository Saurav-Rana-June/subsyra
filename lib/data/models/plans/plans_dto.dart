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

/// Data Transfer Object representing an invoice returned from /api/invoices or /details.
class InvoiceDto {
  const InvoiceDto({
    required this.id,
    required this.invoiceNumber,
    required this.userId,
    required this.subscriptionId,
    this.paymentId,
    required this.subtotal,
    this.taxAmount = 0,
    required this.totalAmount,
    this.currency = 'INR',
    required this.status,
    required this.billingReason,
    this.paidAt,
    this.dueDate,
    required this.createdAt,
    this.planName,
    this.user,
  });

  final int id;
  final String invoiceNumber;
  final int userId;
  final int subscriptionId;
  final int? paymentId;
  final int subtotal;
  final int taxAmount;
  final int totalAmount;
  final String currency;
  final String status;
  final String billingReason;
  final DateTime? paidAt;
  final DateTime? dueDate;
  final DateTime createdAt;
  final String? planName;
  final UserModel? user;

  factory InvoiceDto.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    return InvoiceDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      invoiceNumber: json['invoice_number'] as String? ?? '',
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      subscriptionId: (json['subscription_id'] as num?)?.toInt() ?? 0,
      paymentId: (json['payment_id'] as num?)?.toInt(),
      subtotal: (json['subtotal'] as num?)?.toInt() ?? 0,
      taxAmount: (json['tax_amount'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      currency: json['currency'] as String? ?? 'INR',
      status: json['status'] as String? ?? 'PAID',
      billingReason: json['billing_reason'] as String? ?? 'SUBSCRIPTION_CREATE',
      paidAt: json['paid_at'] != null
          ? DateTime.tryParse(json['paid_at'].toString())
          : null,
      dueDate: json['due_date'] != null
          ? DateTime.tryParse(json['due_date'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? (DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now())
          : DateTime.now(),
      planName: json['plan_name'] as String?,
      user: rawUser is Map<String, dynamic>
          ? UserModel.fromJson(rawUser)
          : null,
    );
  }
}

/// Summary KPI metrics returned from GET /api/invoices/summary.
class InvoiceSummaryDto {
  const InvoiceSummaryDto({
    required this.totalInvoicedAmount,
    required this.collectedPaidAmount,
    required this.pendingOpenAmount,
    required this.uncollectibleAmount,
    required this.totalCount,
    required this.paidCount,
    required this.openCount,
    required this.draftCount,
    required this.uncollectibleCount,
    required this.voidCount,
    required this.collectedPercentage,
    required this.growthPercentage,
  });

  final int totalInvoicedAmount;
  final int collectedPaidAmount;
  final int pendingOpenAmount;
  final int uncollectibleAmount;
  final int totalCount;
  final int paidCount;
  final int openCount;
  final int draftCount;
  final int uncollectibleCount;
  final int voidCount;
  final int collectedPercentage;
  final double growthPercentage;

  factory InvoiceSummaryDto.fromJson(Map<String, dynamic> json) {
    return InvoiceSummaryDto(
      totalInvoicedAmount: (json['total_invoiced_amount'] as num?)?.toInt() ?? 0,
      collectedPaidAmount: (json['collected_paid_amount'] as num?)?.toInt() ?? 0,
      pendingOpenAmount: (json['pending_open_amount'] as num?)?.toInt() ?? 0,
      uncollectibleAmount: (json['uncollectible_amount'] as num?)?.toInt() ?? 0,
      totalCount: (json['total_count'] as num?)?.toInt() ?? 0,
      paidCount: (json['paid_count'] as num?)?.toInt() ?? 0,
      openCount: (json['open_count'] as num?)?.toInt() ?? 0,
      draftCount: (json['draft_count'] as num?)?.toInt() ?? 0,
      uncollectibleCount: (json['uncollectible_count'] as num?)?.toInt() ?? 0,
      voidCount: (json['void_count'] as num?)?.toInt() ?? 0,
      collectedPercentage: (json['collected_percentage'] as num?)?.toInt() ?? 0,
      growthPercentage: (json['growth_percentage'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Data Transfer Object representing a subscription's stored or derived payment method.
class PaymentMethodDto {
  const PaymentMethodDto({
    required this.methodType,
    required this.label,
    this.last4,
    this.expiry,
    this.updatedAt,
  });

  final String methodType;
  final String label;
  final String? last4;
  final String? expiry;
  final DateTime? updatedAt;

  factory PaymentMethodDto.fromJson(Map<String, dynamic> json) {
    return PaymentMethodDto(
      methodType: json['method_type'] as String? ?? 'CARD',
      label: json['label'] as String? ?? 'Razorpay',
      last4: json['last4'] as String?,
      expiry: json['expiry'] as String?,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }
}

/// Data Transfer Object representing an activity timeline entry for a subscription.
class SubscriptionActivityDto {
  const SubscriptionActivityDto({
    required this.id,
    required this.action,
    required this.title,
    required this.description,
    required this.timestamp,
    this.variant = 'neutral',
  });

  final String id;
  final String action;
  final String title;
  final String description;
  final DateTime timestamp;
  final String variant;

  factory SubscriptionActivityDto.fromJson(Map<String, dynamic> json) {
    return SubscriptionActivityDto(
      id: json['id']?.toString() ?? '',
      action: json['action'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? (DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now())
          : DateTime.now(),
      variant: json['variant'] as String? ?? 'neutral',
    );
  }
}

/// FAQ row returned from GET /api/plans/faqs.
class PlanFaqDto {
  const PlanFaqDto({
    required this.id,
    required this.sortOrder,
    required this.question,
    required this.answer,
    this.isActive = true,
  });

  final int id;
  final int sortOrder;
  final String question;
  final String answer;
  final bool isActive;

  factory PlanFaqDto.fromJson(Map<String, dynamic> json) {
    return PlanFaqDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      question: json['question'] as String? ?? '',
      answer: json['answer'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

/// Single feature comparison matrix row from GET /api/plans/feature-comparisons.
class PlanComparisonItemDto {
  const PlanComparisonItemDto({
    required this.id,
    required this.name,
    this.tooltip,
    required this.starter,
    required this.growth,
    required this.enterprise,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final String? tooltip;
  final String starter;
  final String growth;
  final String enterprise;
  final int sortOrder;

  factory PlanComparisonItemDto.fromJson(Map<String, dynamic> json) {
    return PlanComparisonItemDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      tooltip: json['tooltip'] as String?,
      starter: json['starter'] as String? ?? '—',
      growth: json['growth'] as String? ?? '—',
      enterprise: json['enterprise'] as String? ?? '—',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Comparison category grouping with nested items.
class PlanComparisonCategoryDto {
  const PlanComparisonCategoryDto({
    required this.id,
    required this.name,
    required this.sortOrder,
    this.items = const [],
  });

  final int id;
  final String name;
  final int sortOrder;
  final List<PlanComparisonItemDto> items;

  factory PlanComparisonCategoryDto.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return PlanComparisonCategoryDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(PlanComparisonItemDto.fromJson)
          .toList(),
    );
  }
}

/// Consolidated DTO returned from GET /api/subscription/{id}/details.
class SubscriptionDetailsDto {
  const SubscriptionDetailsDto({
    required this.subscription,
    this.invoices = const [],
    this.latestPayment,
    this.paymentMethod,
    this.activity = const [],
  });

  final SubscriptionDto subscription;
  final List<InvoiceDto> invoices;
  final Map<String, dynamic>? latestPayment;
  final PaymentMethodDto? paymentMethod;
  final List<SubscriptionActivityDto> activity;

  factory SubscriptionDetailsDto.fromJson(Map<String, dynamic> json) {
    final subMap = json['subscription'] as Map<String, dynamic>? ?? {};
    final rawInvoices = json['invoices'] as List<dynamic>? ?? const [];
    final rawActivity = json['activity'] as List<dynamic>? ?? const [];
    final rawPm = json['payment_method'] as Map<String, dynamic>?;

    return SubscriptionDetailsDto(
      subscription: SubscriptionDto.fromJson(subMap),
      invoices: rawInvoices
          .whereType<Map<String, dynamic>>()
          .map(InvoiceDto.fromJson)
          .toList(),
      latestPayment: json['latest_payment'] as Map<String, dynamic>?,
      paymentMethod: rawPm != null ? PaymentMethodDto.fromJson(rawPm) : null,
      activity: rawActivity
          .whereType<Map<String, dynamic>>()
          .map(SubscriptionActivityDto.fromJson)
          .toList(),
    );
  }
}

