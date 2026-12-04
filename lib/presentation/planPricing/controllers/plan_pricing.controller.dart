import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/data/methods/app_method.dart';
import 'package:subsyra/data/models/api/api_response.dart';
import 'package:subsyra/data/models/plans/plans_dto.dart';
import 'package:subsyra/data/prototype/prototype_mode.dart';
import 'package:subsyra/data/services/plan_pricing_service.dart';
import 'package:subsyra/data/services/razorpay_checkout_service.dart';
import 'package:subsyra/data/services/subscription_service.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscription_details.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/widgets/others/custom.snackbar.widget.dart';

/// Data model representing a subscription tier in the Plans & Pricing catalog.
class PlanTierModel {
  const PlanTierModel({
    required this.id,
    required this.name,
    required this.tagline,
    required this.monthPrice,
    required this.yearPrice,
    required this.trialDays,
    required this.features,
    this.isPopular = false,
    this.badgeText,
    this.iconData = LucideIcons.layers,
    this.monthlyPlanId,
    this.yearlyPlanId,
  });

  final String id;
  final String name;
  final String tagline;
  final int monthPrice;
  final int yearPrice;
  final int trialDays;
  final List<String> features;
  final bool isPopular;
  final String? badgeText;
  final dynamic iconData;
  final int? monthlyPlanId;
  final int? yearlyPlanId;

  PlanTierModel copyWith({
    String? id,
    String? name,
    String? tagline,
    int? monthPrice,
    int? yearPrice,
    int? trialDays,
    List<String>? features,
    bool? isPopular,
    String? badgeText,
    dynamic iconData,
    int? monthlyPlanId,
    int? yearlyPlanId,
  }) {
    return PlanTierModel(
      id: id ?? this.id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      monthPrice: monthPrice ?? this.monthPrice,
      yearPrice: yearPrice ?? this.yearPrice,
      trialDays: trialDays ?? this.trialDays,
      features: features ?? this.features,
      isPopular: isPopular ?? this.isPopular,
      badgeText: badgeText ?? this.badgeText,
      iconData: iconData ?? this.iconData,
      monthlyPlanId: monthlyPlanId ?? this.monthlyPlanId,
      yearlyPlanId: yearlyPlanId ?? this.yearlyPlanId,
    );
  }
}

/// Data model for an individual row in the feature comparison matrix.
class ComparisonItemModel {
  const ComparisonItemModel({
    required this.name,
    this.tooltip,
    required this.starter,
    required this.growth,
    required this.enterprise,
  });

  final String name;
  final String? tooltip;
  final String starter;
  final String growth;
  final String enterprise;
}

/// Category grouping in the feature comparison matrix.
class ComparisonCategoryModel {
  const ComparisonCategoryModel({required this.name, required this.items});

  final String name;
  final List<ComparisonItemModel> items;
}

/// Frequently Asked Question data model.
class FaqItemModel {
  const FaqItemModel({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// Notice banner notification model after plan change actions.
class PlanPricingNotice {
  const PlanPricingNotice({
    required this.title,
    required this.text,
    required this.bg,
    required this.fg,
  });

  final String title;
  final String text;
  final Color bg;
  final Color fg;
}

/// Single item line in the plan change modal proration breakdown.
class ModalBreakdownLine {
  const ModalBreakdownLine({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;
}

/// Data payload passed to the interactive Plan Change / Proration Preview modal.
class PlanChangeModalData {
  const PlanChangeModalData({
    required this.kind, // 'trial' | 'upgrade' | 'downgrade'
    required this.isTrial,
    required this.title,
    required this.subtitle,
    required this.lines,
    required this.totalLabel,
    required this.total,
    required this.effective,
    required this.cancelLabel,
    required this.confirmLabel,
    this.isLoading = false,
  });

  final String kind;
  final bool isTrial;
  final String title;
  final String subtitle;
  final List<ModalBreakdownLine> lines;
  final String totalLabel;
  final String total;
  final String effective;
  final String cancelLabel;
  final String confirmLabel;
  final bool isLoading;
}

/// Controller managing Plans & Pricing reactive state, live backend API synchronization,
/// proration calculations, cadence switching, FAQ accordion states, and enterprise inquiries.
class PlanPricingController extends GetxController {
  PlanPricingController({
    PlanPricingService? planService,
    SubscriptionService? subscriptionService,
    RazorpayCheckoutService? razorpayService,
  }) : _planService = planService ?? PlanPricingService(),
       _subscriptionService = subscriptionService ?? SubscriptionService(),
       _razorpayService = razorpayService ?? RazorpayCheckoutService();

  final PlanPricingService _planService;
  final SubscriptionService _subscriptionService;
  final RazorpayCheckoutService _razorpayService;

  // ---------------------------------------------------------------------------
  // Reactive State
  // ---------------------------------------------------------------------------

  /// Active billing interval ('month' vs 'year').
  final RxString cadence = 'month'.obs;

  /// Target plan index for modal (0: Starter, 1: Growth, 2: Enterprise, null: closed).
  final RxnInt modalPlanIndex = RxnInt();

  /// Notification banner displayed after an upgrade/downgrade.
  final Rxn<PlanPricingNotice> notice = Rxn<PlanPricingNotice>();

  /// Collapsed state of comparison categories (true = closed, false/null = open).
  final RxMap<int, bool> groupsClosed = <int, bool>{}.obs;

  /// Expansion state of FAQ accordion cards (index 0 is open by default).
  final RxMap<int, bool> faqOpen = <int, bool>{0: true}.obs;

  /// Controls the visibility of the Enterprise Contact Sales modal.
  final RxBool showContactSalesModal = false.obs;

  /// Indicates whether the enterprise contact form is submitting.
  final RxBool isSubmittingContact = false.obs;

  /// Indicates whether active plans are loading from backend.
  final RxBool isLoadingPlans = false.obs;

  /// Indicates whether FAQ + comparison marketing content is loading.
  final RxBool isLoadingMarketingContent = false.obs;

  final RxBool hasLoadedFaqsFromApi = false.obs;
  final RxBool hasLoadedComparisonsFromApi = false.obs;

  final RxList<FaqItemModel> apiFaqs = <FaqItemModel>[].obs;
  final RxList<ComparisonCategoryModel> apiComparisonCategories =
      <ComparisonCategoryModel>[].obs;

  /// Indicates whether user subscriptions are loading.
  final RxBool isLoadingSubscription = false.obs;

  /// Indicates whether proration preview calculation is loading from API.
  final RxBool isLoadingProration = false.obs;

  /// Indicates whether a plan change execution is in progress.
  final RxBool isSubmittingChange = false.obs;

  /// Active plans fetched from GET /api/plans.
  final RxList<PlanPricingDto> apiPlans = <PlanPricingDto>[].obs;

  /// Active user subscription fetched from GET /api/subscription.
  final Rxn<SubscriptionDto> activeSubscription = Rxn<SubscriptionDto>();

  /// Proration calculation preview fetched from GET /api/subscription/{id}/preview-change.
  final Rxn<ProrationPreviewDto> activeProrationPreview =
      Rxn<ProrationPreviewDto>();

  // ---------------------------------------------------------------------------
  // Text Editing Controllers (Enterprise Inquiries)
  // ---------------------------------------------------------------------------
  late final TextEditingController contactNameController;
  late final TextEditingController contactEmailController;
  late final TextEditingController contactCompanyController;
  late final TextEditingController contactVolumeController;
  late final TextEditingController contactMessageController;

  @override
  void onInit() {
    super.onInit();
    contactNameController = TextEditingController();
    contactEmailController = TextEditingController();
    contactCompanyController = TextEditingController();
    contactVolumeController = TextEditingController();
    contactMessageController = TextEditingController();

    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (!isTest) {
      fetchActivePlans();
      fetchActiveSubscription();
      fetchMarketingContent();
    }
  }

  @override
  void onClose() {
    final controllers = [
      contactNameController,
      contactEmailController,
      contactCompanyController,
      contactVolumeController,
      contactMessageController,
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final c in controllers) {
        c.dispose();
      }
    });
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // API Operations
  // ---------------------------------------------------------------------------

  /// Fetches all active pricing plan tiers via GET /api/plans
  Future<void> fetchActivePlans() async {
    if (PrototypeMode.enabled) {
      isLoadingPlans.value = false;
      return;
    }
    isLoadingPlans.value = true;
    final response = await _planService.getActivePlans();
    isLoadingPlans.value = false;

    if (response.success && response.data != null) {
      apiPlans.assignAll(response.data!);
    }
  }

  /// Fetches FAQs and feature comparison matrix from GET /api/plans/faqs and /feature-comparisons.
  Future<void> fetchMarketingContent({bool silent = false}) async {
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return;

    if (PrototypeMode.guardFetch(
      silent: silent,
      setLoading: (v) => isLoadingMarketingContent.value = v,
    )) {
      return;
    }

    if (!silent) {
      isLoadingMarketingContent.value = true;
    }

    try {
      final results = await Future.wait([
        _planService.getPlanFaqs(),
        _planService.getPlanFeatureComparisons(),
      ]);

      final faqResponse =
          results[0] as ApiResponse<List<PlanFaqDto>>;
      final comparisonResponse =
          results[1] as ApiResponse<List<PlanComparisonCategoryDto>>;

      if (faqResponse.success && faqResponse.data != null) {
        apiFaqs.assignAll(_mapFaqs(faqResponse.data!));
        hasLoadedFaqsFromApi.value = apiFaqs.isNotEmpty;
      }

      if (comparisonResponse.success && comparisonResponse.data != null) {
        apiComparisonCategories.assignAll(
          _mapComparisonCategories(comparisonResponse.data!),
        );
        hasLoadedComparisonsFromApi.value =
            apiComparisonCategories.isNotEmpty;
      }
    } finally {
      if (!silent) {
        isLoadingMarketingContent.value = false;
      }
    }
  }

  List<FaqItemModel> _mapFaqs(List<PlanFaqDto> rows) {
    final sorted = List<PlanFaqDto>.from(rows)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return sorted
        .map(
          (f) => FaqItemModel(question: f.question, answer: f.answer),
        )
        .toList();
  }

  List<ComparisonCategoryModel> _mapComparisonCategories(
    List<PlanComparisonCategoryDto> categories,
  ) {
    final sorted = List<PlanComparisonCategoryDto>.from(categories)
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return sorted.map((category) {
      final items = List<PlanComparisonItemDto>.from(category.items)
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return ComparisonCategoryModel(
        name: category.name,
        items: items
            .map(
              (item) => ComparisonItemModel(
                name: item.name,
                tooltip: item.tooltip,
                starter: item.starter,
                growth: item.growth,
                enterprise: item.enterprise,
              ),
            )
            .toList(),
      );
    }).toList();
  }

  /// Fetches the authenticated user's active subscription via GET /api/subscription
  Future<void> fetchActiveSubscription() async {
    final token = AppMethod.getUserToken();
    if (token == null || token.isEmpty) {
      activeSubscription.value = null;
      return;
    }

    if (PrototypeMode.enabled) {
      isLoadingSubscription.value = false;
      activeSubscription.value = null;
      return;
    }

    isLoadingSubscription.value = true;
    final response = await _subscriptionService.getMySubscriptions();
    isLoadingSubscription.value = false;

    if (response.success && response.data != null && response.data!.isNotEmpty) {
      // Find active or trialing subscription, or take the latest
      final activeSub = response.data!.firstWhereOrNull(
        (s) => s.status == 'ACTIVE' || s.status == 'TRIALING',
      );
      activeSubscription.value = activeSub ?? response.data!.first;
    } else {
      activeSubscription.value = null;
    }
  }

  // ---------------------------------------------------------------------------
  // Dynamic Catalog Mapping
  // ---------------------------------------------------------------------------

  static const List<PlanTierModel> defaultTiers = [
    PlanTierModel(
      id: 'starter',
      name: 'Starter',
      tagline:
          'For individuals and small teams getting started with recurring billing.',
      monthPrice: 499,
      yearPrice: 4990,
      trialDays: 14,
      iconData: LucideIcons.zap,
      features: [
        'Up to 100 active subscriptions',
        '2 team members',
        'Automated invoicing',
        'Customer portal',
        'Basic MRR dashboard',
        '24h email support',
      ],
    ),
    PlanTierModel(
      id: 'growth',
      name: 'Growth',
      tagline:
          'For growing teams that need automation, deeper reporting and faster support.',
      monthPrice: 1499,
      yearPrice: 14990,
      trialDays: 14,
      isPopular: true,
      badgeText: 'Most Popular',
      iconData: LucideIcons.layers,
      features: [
        'Up to 1,000 active subscriptions',
        '10 team members',
        'Smart dunning automation',
        'Advanced analytics & churn',
        'Role-based access',
        '4h priority support',
      ],
    ),
    PlanTierModel(
      id: 'enterprise',
      name: 'Enterprise',
      tagline:
          'For organisations that need scale, custom rules and a dedicated team.',
      monthPrice: 4999,
      yearPrice: 49990,
      trialDays: 0,
      badgeText: 'Custom SLAs',
      iconData: LucideIcons.shieldCheck,
      features: [
        'Unlimited active subscriptions',
        'Unlimited team members',
        'Custom dunning rules',
        'Revenue forecasts & ARR tracking',
        'SSO and audit logs',
        '1h dedicated Slack support',
      ],
    ),
  ];

  static String _humanizeFeatureKey(String key) {
    final normalized = key.trim().replaceAll('_', ' ');
    if (normalized.isEmpty) return key;
    return normalized[0].toUpperCase() + normalized.substring(1);
  }

  static List<String> _featureBulletsFromDto(
    PlanPricingDto? dto,
    List<String> fallback,
  ) {
    if (dto == null) return fallback;

    final raw = dto.features;
    if (raw != null && raw.isNotEmpty) {
      final bullets = raw['bullets'] ?? raw['highlights'];
      if (bullets is List && bullets.isNotEmpty) {
        return bullets.map((e) => e.toString()).toList();
      }

      final lines = <String>[];
      for (final entry in raw.entries) {
        final key = entry.key.toString();
        if (key == 'bullets' || key == 'highlights') continue;
        final value = entry.value;
        if (value == false || value == null) continue;
        if (value == true) {
          lines.add(_humanizeFeatureKey(key));
        } else {
          final label = _humanizeFeatureKey(key);
          if (key == 'active_subscriptions') {
            lines.add('Up to $value active subscriptions');
          } else if (key == 'team_members') {
            lines.add('$value team members');
          } else if (key == 'support') {
            lines.add('$value support');
          } else {
            lines.add('$label: $value');
          }
        }
      }
      if (lines.isNotEmpty) return lines;
    }

    final description = dto.description?.trim();
    if (description != null && description.isNotEmpty) {
      return [description];
    }

    return fallback;
  }

  static String _taglineFromDto(PlanPricingDto? dto, String fallback) {
    final description = dto?.description?.trim();
    if (description != null && description.isNotEmpty) {
      return description;
    }
    return fallback;
  }

  /// Merges backend API plan records into rich frontend UI models.
  List<PlanTierModel> get tiers {
    if (apiPlans.isEmpty) return defaultTiers;

    PlanPricingDto? findPlan(String tierKeyword, String interval) {
      return apiPlans.firstWhereOrNull(
        (p) =>
            p.name.toLowerCase().contains(tierKeyword.toLowerCase()) &&
            p.billingInterval == interval,
      );
    }

    final starterMonthly = findPlan('starter', 'month');
    final starterYearly = findPlan('starter', 'year');
    final growthMonthly = findPlan('growth', 'month');
    final growthYearly = findPlan('growth', 'year');
    final entMonthly = findPlan('enterprise', 'month');
    final entYearly = findPlan('enterprise', 'year');

    return [
      defaultTiers[0].copyWith(
        tagline: _taglineFromDto(starterMonthly, defaultTiers[0].tagline),
        monthPrice: starterMonthly != null
            ? starterMonthly.priceAmount ~/ 100
            : defaultTiers[0].monthPrice,
        yearPrice: starterYearly != null
            ? starterYearly.priceAmount ~/ 100
            : defaultTiers[0].yearPrice,
        trialDays: starterMonthly?.trialPeriodDays ?? defaultTiers[0].trialDays,
        features: _featureBulletsFromDto(
          starterMonthly ?? starterYearly,
          defaultTiers[0].features,
        ),
        monthlyPlanId: starterMonthly?.id,
        yearlyPlanId: starterYearly?.id,
      ),
      defaultTiers[1].copyWith(
        tagline: _taglineFromDto(growthMonthly, defaultTiers[1].tagline),
        monthPrice: growthMonthly != null
            ? growthMonthly.priceAmount ~/ 100
            : defaultTiers[1].monthPrice,
        yearPrice: growthYearly != null
            ? growthYearly.priceAmount ~/ 100
            : defaultTiers[1].yearPrice,
        trialDays: growthMonthly?.trialPeriodDays ?? defaultTiers[1].trialDays,
        features: _featureBulletsFromDto(
          growthMonthly ?? growthYearly,
          defaultTiers[1].features,
        ),
        monthlyPlanId: growthMonthly?.id,
        yearlyPlanId: growthYearly?.id,
      ),
      defaultTiers[2].copyWith(
        tagline: _taglineFromDto(entMonthly, defaultTiers[2].tagline),
        monthPrice: entMonthly != null
            ? entMonthly.priceAmount ~/ 100
            : defaultTiers[2].monthPrice,
        yearPrice: entYearly != null
            ? entYearly.priceAmount ~/ 100
            : defaultTiers[2].yearPrice,
        trialDays: entMonthly?.trialPeriodDays ?? defaultTiers[2].trialDays,
        features: _featureBulletsFromDto(
          entMonthly ?? entYearly,
          defaultTiers[2].features,
        ),
        monthlyPlanId: entMonthly?.id,
        yearlyPlanId: entYearly?.id,
      ),
    ];
  }

  static const List<ComparisonCategoryModel> defaultComparisonCategories = [
    ComparisonCategoryModel(
      name: 'Core Limits',
      items: [
        ComparisonItemModel(
          name: 'Active subscriptions',
          starter: '100',
          growth: '1,000',
          enterprise: 'Unlimited',
        ),
        ComparisonItemModel(
          name: 'Team members',
          starter: '2',
          growth: '10',
          enterprise: 'Unlimited',
        ),
        ComparisonItemModel(
          name: 'API requests per month',
          starter: '10,000',
          growth: '100,000',
          enterprise: 'Custom',
        ),
      ],
    ),
    ComparisonCategoryModel(
      name: 'Automation & Dunning',
      items: [
        ComparisonItemModel(
          name: 'Smart dunning automation',
          tooltip:
              'Automatic retries and reminders when a renewal payment fails, before access is paused.',
          starter: '—',
          growth: '✓',
          enterprise: '✓ Custom rules',
        ),
        ComparisonItemModel(
          name: 'Webhook endpoints',
          tooltip:
              'URLs we call to notify your systems about subscription and payment events.',
          starter: '2',
          growth: '10',
          enterprise: 'Unlimited',
        ),
        ComparisonItemModel(
          name: 'Automated invoicing',
          starter: '✓',
          growth: '✓',
          enterprise: '✓',
        ),
      ],
    ),
    ComparisonCategoryModel(
      name: 'Analytics & Reporting',
      items: [
        ComparisonItemModel(
          name: 'MRR and churn dashboard',
          starter: 'Basic',
          growth: 'Advanced',
          enterprise: 'Advanced',
        ),
        ComparisonItemModel(
          name: 'Data export',
          starter: 'CSV',
          growth: 'CSV and API',
          enterprise: 'Custom sync',
        ),
        ComparisonItemModel(
          name: 'Revenue forecasts and ARR',
          starter: '—',
          growth: '—',
          enterprise: '✓',
        ),
      ],
    ),
    ComparisonCategoryModel(
      name: 'Support & SLAs',
      items: [
        ComparisonItemModel(
          name: 'Response time',
          starter: '24h email',
          growth: '4h priority',
          enterprise: '1h dedicated Slack',
        ),
        ComparisonItemModel(
          name: 'Dedicated account manager',
          starter: '—',
          growth: '—',
          enterprise: '✓',
        ),
      ],
    ),
    ComparisonCategoryModel(
      name: 'Security & Compliance',
      items: [
        ComparisonItemModel(
          name: 'Role-based access',
          starter: '—',
          growth: '✓',
          enterprise: '✓',
        ),
        ComparisonItemModel(
          name: 'SSO (SAML)',
          starter: '—',
          growth: '—',
          enterprise: '✓',
        ),
        ComparisonItemModel(
          name: 'Audit logs',
          starter: '—',
          growth: '30 days',
          enterprise: 'Unlimited',
        ),
      ],
    ),
  ];

  static const List<FaqItemModel> defaultFaqs = [
    FaqItemModel(
      question: 'How does the free trial work?',
      answer:
          'Eligible plans start with a free trial. You are not charged while the trial is running, and billing begins on the day it ends. A trial can only be used once per plan.',
    ),
    FaqItemModel(
      question: 'What happens when I upgrade mid-cycle?',
      answer:
          'You get credit for the unused days on your current plan, and you pay the prorated price of the new plan for the rest of the period. The upgrade takes effect immediately.',
    ),
    FaqItemModel(
      question: 'What happens when I downgrade?',
      answer:
          'A downgrade is scheduled for your next renewal date. You keep your current plan and its features until then, and you are not charged today.',
    ),
    FaqItemModel(
      question: 'Can I cancel anytime?',
      answer:
          'Yes. Cancelling keeps your access until the end of the billing period you have already paid for, and you will not be charged again.',
    ),
    FaqItemModel(
      question: 'What payment methods are supported?',
      answer:
          'UPI, credit and debit cards, and net banking through our payment gateway.',
    ),
    FaqItemModel(
      question: 'Are prices inclusive of tax?',
      answer:
          'Prices are shown before GST. 18% GST is added at checkout and itemised on every invoice.',
    ),
  ];

  // ---------------------------------------------------------------------------
  // Getters & Perspective Resolvers
  // ---------------------------------------------------------------------------
  List<ComparisonCategoryModel> get comparisonCategories =>
      hasLoadedComparisonsFromApi.value
      ? apiComparisonCategories.toList()
      : defaultComparisonCategories;
  List<FaqItemModel> get faqs =>
      hasLoadedFaqsFromApi.value ? apiFaqs.toList() : defaultFaqs;

  bool get isMonthly => cadence.value == 'month';

  /// Resolves active subscriber plan index (-1: none, 0: starter, 1: growth, 2: enterprise).
  int get curIdx {
    final sub = activeSubscription.value;
    if (sub == null) return -1;

    final planName = sub.plan?.name.toLowerCase() ?? '';
    if (planName.contains('starter')) return 0;
    if (planName.contains('growth')) return 1;
    if (planName.contains('enterprise')) return 2;
    return -1;
  }

  /// Whether current active subscription is on a free trial.
  bool get isTrial => activeSubscription.value?.status == 'TRIALING';

  /// Effective price for tier based on current cadence.
  int getPrice(PlanTierModel plan) =>
      isMonthly ? plan.monthPrice : plan.yearPrice;

  /// Returns target plan ID from backend for current tier and cadence.
  int? getPlanIdForTier(PlanTierModel plan) =>
      isMonthly ? plan.monthlyPlanId : plan.yearlyPlanId;

  String get todayRenewal {
    final end = activeSubscription.value?.currentPeriodEnd;
    if (end != null) {
      return '${end.day.toString().padLeft(2, '0')}.${end.month.toString().padLeft(2, '0')}.${end.year}';
    }
    return isMonthly ? '10.11.2026' : '15.05.2027';
  }

  int get remainingDays {
    final preview = activeProrationPreview.value;
    if (preview != null) return preview.daysRemainingInPeriod;

    final end = activeSubscription.value?.currentPeriodEnd;
    if (end != null) {
      final diff = end.difference(DateTime.now()).inDays;
      return diff > 0 ? diff : 0;
    }
    return isMonthly ? 16 : 200;
  }

  int get cycleDays {
    final preview = activeProrationPreview.value;
    if (preview != null) return preview.totalDaysInPeriod;
    return isMonthly ? 30 : 365;
  }

  /// Savings string against monthly rate.
  String getSavingText(PlanTierModel plan) {
    if (isMonthly) return '';
    final savingAmount = plan.monthPrice * 12 - plan.yearPrice;
    return 'Save ${formatCurrencyNoDecimals(savingAmount)} a year vs monthly';
  }

  /// Calculates proration breakdown for active modal target.
  PlanChangeModalData? get activeModalData {
    final targetIndex = modalPlanIndex.value;
    if (targetIndex == null || curIdx < 0 || targetIndex == curIdx) {
      return null;
    }

    final target = tiers[targetIndex];
    final cur = tiers[curIdx];
    final isUpgrade = targetIndex > curIdx;

    if (isLoadingProration.value) {
      return PlanChangeModalData(
        kind: isUpgrade ? 'upgrade' : 'downgrade',
        isTrial: isTrial,
        title: '${isUpgrade ? "Upgrade" : "Downgrade"} to ${target.name}',
        subtitle: 'Calculating exact prorated adjustment with billing gateway...',
        lines: const [],
        totalLabel: 'Total',
        total: '...',
        effective: 'Calculating...',
        cancelLabel: 'Cancel',
        confirmLabel: 'Please wait...',
        isLoading: true,
      );
    }

    final preview = activeProrationPreview.value;

    // Use live API proration data if available
    if (preview != null) {
      if (preview.changeType == 'UPGRADE') {
        final credit = preview.unusedCredit / 100.0;
        final charge = preview.newPlanCharge / 100.0;
        final net = preview.netAmountDue / 100.0;
        final gst = net * 0.18;
        final total = net + gst;

        return PlanChangeModalData(
          kind: 'upgrade',
          isTrial: isTrial,
          title: 'Upgrade to ${target.name}',
          subtitle:
              'Review the prorated charge for the remaining ${preview.daysRemainingInPeriod} days of this billing period.',
          lines: [
            ModalBreakdownLine(
              label:
                  'Unused credit from ${cur.name} (${preview.daysRemainingInPeriod} days)',
              value: '− ${formatCurrencyWithDecimals(credit)}',
              color: AppColors.successText,
            ),
            ModalBreakdownLine(
              label:
                  '${target.name} for the remaining ${preview.daysRemainingInPeriod} days',
              value: formatCurrencyWithDecimals(charge),
            ),
            ModalBreakdownLine(
              label: 'Net amount',
              value: formatCurrencyWithDecimals(net),
            ),
            ModalBreakdownLine(
              label: 'GST (18%)',
              value: formatCurrencyWithDecimals(gst),
            ),
          ],
          totalLabel: 'Pay today',
          total: formatCurrencyWithDecimals(total),
          effective: 'Takes effect immediately',
          cancelLabel: 'Cancel',
          confirmLabel: 'Pay & Upgrade Now',
        );
      } else {
        // Downgrade
        return PlanChangeModalData(
          kind: 'downgrade',
          isTrial: false,
          title: 'Downgrade to ${target.name}',
          subtitle:
              'Your current plan stays active until the end of this billing period.',
          lines: [
            ModalBreakdownLine(
              label: 'Current plan',
              value: '${cur.name} · ${formatCurrencyNoDecimals(getPrice(cur))}',
            ),
            ModalBreakdownLine(
              label: 'New plan',
              value:
                  '${target.name} · ${formatCurrencyNoDecimals(getPrice(target))}',
            ),
            ModalBreakdownLine(
              label: 'Charge today',
              value: formatCurrencyWithDecimals(0),
            ),
          ],
          totalLabel: 'New price from renewal',
          total: formatCurrencyNoDecimals(getPrice(target)),
          effective: 'Effective on next renewal ($todayRenewal)',
          cancelLabel: 'Cancel',
          confirmLabel: 'Schedule Downgrade',
        );
      }
    }

    // Fallback simulation if offline or pending API response
    if (isTrial) {
      final base = getPrice(target).toDouble();
      final gst = base * 0.18;
      return PlanChangeModalData(
        kind: 'trial',
        isTrial: true,
        title: 'Switch to ${target.name}?',
        subtitle: 'You are currently on the Starter free trial.',
        lines: [
          ModalBreakdownLine(
            label: 'New plan',
            value: '${target.name} · ${isMonthly ? 'Monthly' : 'Yearly'}',
          ),
          ModalBreakdownLine(
            label: 'Plan fee',
            value: formatCurrencyWithDecimals(base),
          ),
          ModalBreakdownLine(
            label: 'GST (18%)',
            value: formatCurrencyWithDecimals(gst),
          ),
        ],
        totalLabel: 'Charged today',
        total: formatCurrencyWithDecimals(base + gst),
        effective: 'Immediately, trial ends',
        cancelLabel: 'Keep Trial',
        confirmLabel: 'Switch & Pay',
      );
    }

    if (isUpgrade) {
      final frac = remainingDays / cycleDays;
      final credit = getPrice(cur) * frac;
      final charge = getPrice(target) * frac;
      final net = charge - credit;
      final gst = net * 0.18;

      return PlanChangeModalData(
        kind: 'upgrade',
        isTrial: false,
        title: 'Upgrade to ${target.name}',
        subtitle:
            'Review the prorated charge for the rest of this billing period.',
        lines: [
          ModalBreakdownLine(
            label: 'Unused credit from ${cur.name} ($remainingDays days)',
            value: '− ${formatCurrencyWithDecimals(credit)}',
            color: AppColors.successText,
          ),
          ModalBreakdownLine(
            label: '${target.name} for the remaining $remainingDays days',
            value: formatCurrencyWithDecimals(charge),
          ),
          ModalBreakdownLine(
            label: 'Net amount',
            value: formatCurrencyWithDecimals(net),
          ),
          ModalBreakdownLine(
            label: 'GST (18%)',
            value: formatCurrencyWithDecimals(gst),
          ),
        ],
        totalLabel: 'Pay today',
        total: formatCurrencyWithDecimals(net + gst),
        effective: 'Takes effect immediately',
        cancelLabel: 'Cancel',
        confirmLabel: 'Pay & Upgrade Now',
      );
    }

    // Downgrade
    return PlanChangeModalData(
      kind: 'downgrade',
      isTrial: false,
      title: 'Downgrade to ${target.name}',
      subtitle:
          'Your current plan stays active until the end of this billing period.',
      lines: [
        ModalBreakdownLine(
          label: 'Current plan',
          value: '${cur.name} · ${formatCurrencyNoDecimals(getPrice(cur))}',
        ),
        ModalBreakdownLine(
          label: 'New plan',
          value:
              '${target.name} · ${formatCurrencyNoDecimals(getPrice(target))}',
        ),
        ModalBreakdownLine(
          label: 'Charge today',
          value: formatCurrencyWithDecimals(0),
        ),
      ],
      totalLabel: 'New price from renewal',
      total: formatCurrencyNoDecimals(getPrice(target)),
      effective: 'Effective on next renewal ($todayRenewal)',
      cancelLabel: 'Cancel',
      confirmLabel: 'Schedule Downgrade',
    );
  }

  // ---------------------------------------------------------------------------
  // User Actions
  // ---------------------------------------------------------------------------

  /// Changes billing interval cadence ('month' vs 'year').
  void setCadence(String newCadence) {
    cadence.value = newCadence;
  }

  /// Opens the plan change modal for target tier index and triggers API proration preview.
  Future<void> openChangeModal(int planIndex) async {
    modalPlanIndex.value = planIndex;
    notice.value = null;
    activeProrationPreview.value = null;

    final target = tiers[planIndex];
    final targetPlanId = getPlanIdForTier(target);

    // New visitor with live backend catalog: proceed directly to subscription + Razorpay checkout if required
    if (activeSubscription.value == null) {
      if (targetPlanId != null) {
        await confirmChange();
      } else {
        modalPlanIndex.value = null;
      }
      return;
    }

    // If customer has a live subscription, calculate proration via API
    if (targetPlanId != null && !PrototypeMode.enabled) {
      isLoadingProration.value = true;
      final response = await _subscriptionService.previewPlanChange(
        subscriptionId: activeSubscription.value!.id,
        newPlanId: targetPlanId,
      );
      isLoadingProration.value = false;

      if (response.success && response.data != null) {
        activeProrationPreview.value = response.data;
      }
    }
  }

  /// Closes the plan change modal without committing.
  void closeChangeModal() {
    modalPlanIndex.value = null;
    activeProrationPreview.value = null;
  }

  /// Confirms the plan change / proration payment via POST /api/subscription/{id}/change-plan
  /// and opens Razorpay Checkout whenever payment is due.
  Future<void> confirmChange() async {
    final targetIndex = modalPlanIndex.value;
    if (targetIndex == null) return;

    final target = tiers[targetIndex];

    if (PrototypeMode.enabled) {
      isSubmittingChange.value = false;
      modalPlanIndex.value = null;
      activeProrationPreview.value = null;
      _emitPlanNotice(
        bg: AppColors.successContainer,
        fg: AppColors.successText,
        title: 'You are now on ${target.name}',
        text: 'Plan change simulated (prototype — no API call).',
      );
      return;
    }
    final targetPlanId = getPlanIdForTier(target);
    final modal = activeModalData;

    isSubmittingChange.value = true;

    // 1. Live customer with an existing subscription
    if (activeSubscription.value != null && targetPlanId != null) {
      final response = await _subscriptionService.changePlan(
        subscriptionId: activeSubscription.value!.id,
        newPlanId: targetPlanId,
      );

      if (!response.success) {
        isSubmittingChange.value = false;
        return;
      }

      if (modal?.kind == 'downgrade') {
        isSubmittingChange.value = false;
        modalPlanIndex.value = null;
        activeProrationPreview.value = null;
        _emitPlanNotice(
          bg: AppColors.infoContainer,
          fg: AppColors.infoText,
          title: 'Downgrade scheduled',
          text:
              'Your plan will change to ${target.name} on $todayRenewal. Nothing was charged today.',
          isSuccess: false,
        );
        await refreshPlanDependentData();
        return;
      }

      final checkoutData = response.data ?? const <String, dynamic>{};
      final hasRazorpayOrder =
          (checkoutData['razorpay_order_id'] as String?)?.isNotEmpty == true &&
          (checkoutData['razorpay_key_id'] as String?)?.isNotEmpty == true;

      if (hasRazorpayOrder) {
        await _completeRazorpayOrder(
          checkoutData: checkoutData,
          description: 'Upgrade to ${target.name}',
          successTitle: 'You are now on ${target.name}',
          successText:
              'Payment verified and your plan was upgraded immediately.',
          cancelledTitle: 'Payment Cancelled',
          cancelledText:
              'You closed Razorpay checkout before completing your upgrade.',
        );
      } else {
        isSubmittingChange.value = false;
        modalPlanIndex.value = null;
        activeProrationPreview.value = null;
        _emitPlanNotice(
          bg: AppColors.successContainer,
          fg: AppColors.successText,
          title: 'You are now on ${target.name}',
          text:
              'Your plan was upgraded and the prorated amount has been charged.',
        );
        await refreshPlanDependentData();
      }
      return;
    }

    // 2. New subscriber without an active subscription
    if (targetPlanId != null) {
      final response = await _subscriptionService.createSubscription(
        planId: targetPlanId,
      );

      if (!response.success || response.data == null) {
        isSubmittingChange.value = false;
        modalPlanIndex.value = null;
        return;
      }

      final createdSub = response.data!;
      if (createdSub.status == 'PENDING_PAYMENT') {
        final checkoutResp = await _subscriptionService.initiateCheckout(
          createdSub.id,
        );
        if (checkoutResp.success && checkoutResp.data != null) {
          await _completeRazorpayOrder(
            checkoutData: checkoutResp.data!,
            description: '${target.name} Subscription',
            successTitle: 'You are now on ${target.name}',
            successText:
                'Payment verified and your ${target.name} subscription is now active.',
            cancelledTitle: 'Payment Pending',
            cancelledText:
                'Subscription created in Pending Payment state. Complete checkout anytime from Subscriptions.',
          );
          return;
        }
      }

      isSubmittingChange.value = false;
      modalPlanIndex.value = null;
      _emitPlanNotice(
        bg: AppColors.successContainer,
        fg: AppColors.successText,
        title: 'Subscribed to ${target.name}',
        text: response.message ?? 'Subscription initiated successfully.',
      );
      await refreshPlanDependentData();
      return;
    }

    // Fallback simulation (offline widget tests)
    isSubmittingChange.value = false;
    modalPlanIndex.value = null;

    if (modal?.kind == 'downgrade') {
      _emitPlanNotice(
        bg: AppColors.infoContainer,
        fg: AppColors.infoText,
        title: 'Downgrade scheduled',
        text:
            'Your plan will change to ${target.name} on $todayRenewal. Nothing was charged today.',
        isSuccess: false,
      );
    } else {
      final cur = activeSubscription.value;
      if (cur != null) {
        activeSubscription.value = SubscriptionDto(
          id: cur.id,
          userId: cur.userId,
          planId: cur.planId,
          status: 'ACTIVE',
          priceAmount: getPrice(target) * 100,
          billingInterval: cur.billingInterval,
          currentPeriodStart: cur.currentPeriodStart,
          currentPeriodEnd: cur.currentPeriodEnd,
          plan: PlanPricingDto(
            id: cur.plan?.id ?? 0,
            name: target.name,
            priceAmount: getPrice(target) * 100,
            billingInterval: cur.billingInterval,
          ),
        );
      }
      _emitPlanNotice(
        bg: AppColors.successContainer,
        fg: AppColors.successText,
        title: 'You are now on ${target.name}',
        text: 'Your plan was upgraded and the prorated amount has been charged.',
      );
    }
  }

  Future<void> _completeRazorpayOrder({
    required Map<String, dynamic> checkoutData,
    required String description,
    required String successTitle,
    required String successText,
    required String cancelledTitle,
    required String cancelledText,
  }) async {
    final payResult = await _razorpayService.openAndVerifyCheckout(
      checkoutData: checkoutData,
      subscriptionService: _subscriptionService,
      description: description,
    );

    isSubmittingChange.value = false;
    modalPlanIndex.value = null;
    activeProrationPreview.value = null;

    if (payResult.isVerified) {
      _emitPlanNotice(
        bg: AppColors.successContainer,
        fg: AppColors.successText,
        title: successTitle,
        text: successText,
      );
      await refreshPlanDependentData();
    } else if (payResult.isCancelled) {
      CustomSnackbar.showInfo(title: cancelledTitle, message: cancelledText);
      await fetchActiveSubscription();
    } else {
      CustomSnackbar.showFailure(
        title: 'Payment Failed',
        message: payResult.errorMessage ?? 'Unable to verify payment.',
      );
      await fetchActiveSubscription();
    }
  }

  /// Refreshes all active-plan and billing endpoints across registered controllers
  /// (plans catalog, active subscription, dashboard summary, subscriptions list/details, and invoices).
  Future<void> refreshPlanDependentData() async {
    await Future.wait([
      fetchActiveSubscription(),
      fetchActivePlans(),
      fetchMarketingContent(silent: true),
    ]);

    final dependentRefreshes = <Future<void>>[];

    if (Get.isRegistered<DashboardController>()) {
      dependentRefreshes.add(
        Get.find<DashboardController>().fetchDashboardData(silent: true),
      );
    }
    if (Get.isRegistered<SubscriptionsController>()) {
      dependentRefreshes.add(
        Get.find<SubscriptionsController>().fetchSubscriptions(silent: true),
      );
    }
    if (Get.isRegistered<SubscriptionDetailsController>()) {
      final detailsController = Get.find<SubscriptionDetailsController>();
      final detailSubId =
          detailsController.currentSubscription.value?.subscriptionId ??
          activeSubscription.value?.id;
      if (detailSubId != null) {
        dependentRefreshes.add(
          detailsController.fetchDetails(detailSubId, silent: true),
        );
      }
    }
    if (Get.isRegistered<InvoicesController>()) {
      dependentRefreshes.add(
        Get.find<InvoicesController>().fetchInvoicesData(silent: true),
      );
    }

    if (dependentRefreshes.isNotEmpty) {
      await Future.wait(dependentRefreshes);
    }
  }

  void _emitPlanNotice({
    required Color bg,
    required Color fg,
    required String title,
    required String text,
    bool isSuccess = true,
  }) {
    notice.value = PlanPricingNotice(bg: bg, fg: fg, title: title, text: text);
    if (isSuccess) {
      CustomSnackbar.showSuccess(title: title, message: text);
    } else {
      CustomSnackbar.showInfo(title: title, message: text);
    }
  }

  /// Dismisses active notice banner.
  void dismissNotice() {
    notice.value = null;
  }

  /// Toggles expansion of a comparison table category.
  void toggleGroup(int groupIndex) {
    final isOpen = !(groupsClosed[groupIndex] ?? false);
    groupsClosed[groupIndex] = isOpen;
  }

  bool isGroupOpen(int groupIndex) => !(groupsClosed[groupIndex] ?? false);

  /// Toggles expansion of a specific FAQ accordion card.
  void toggleFaq(int index) {
    final current = faqOpen[index] ?? false;
    faqOpen[index] = !current;
  }

  bool isFaqOpen(int index) => faqOpen[index] ?? false;

  /// Opens the Enterprise Contact Sales modal.
  void openContactSales() {
    showContactSalesModal.value = true;
  }

  /// Closes the Enterprise Contact Sales modal.
  void closeContactSales() {
    showContactSalesModal.value = false;
  }

  /// Submits the enterprise inquiry form via POST /api/inquiries
  Future<void> submitContactSales() async {
    final name = contactNameController.text.trim();
    final email = contactEmailController.text.trim();

    if (name.isEmpty || email.isEmpty) {
      CustomSnackbar.showWarning(
        title: 'Required Fields',
        message: 'Please enter your full name and work email address.',
      );
      return;
    }

    if (PrototypeMode.guardMutation(
      _planService,
      title: 'Inquiry Sent',
      message: 'Enterprise inquiry recorded (prototype — no API call).',
    )) {
      showContactSalesModal.value = false;
      contactNameController.clear();
      contactEmailController.clear();
      contactCompanyController.clear();
      contactVolumeController.clear();
      contactMessageController.clear();
      return;
    }

    isSubmittingContact.value = true;
    final response = await _planService.submitEnterpriseInquiry(
      EnterpriseInquiryRequestDto(
        fullName: name,
        email: email,
        companyName: contactCompanyController.text.trim().isNotEmpty
            ? contactCompanyController.text.trim()
            : null,
        monthlyVolume: contactVolumeController.text.trim().isNotEmpty
            ? contactVolumeController.text.trim()
            : null,
        message: contactMessageController.text.trim().isNotEmpty
            ? contactMessageController.text.trim()
            : null,
      ),
    );
    isSubmittingContact.value = false;

    if (response.success) {
      showContactSalesModal.value = false;
      contactNameController.clear();
      contactEmailController.clear();
      contactCompanyController.clear();
      contactVolumeController.clear();
      contactMessageController.clear();

      CustomSnackbar.showSuccess(
        title: 'Inquiry Received',
        message: response.message ??
            'Our enterprise solutions architect will reach out within 2 business hours.',
      );
    } else {
      CustomSnackbar.showFailure(
        title: 'Submission Failed',
        message: response.message ??
            'Failed to submit inquiry. Please try again later.',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Currency Formatters
  // ---------------------------------------------------------------------------
  String formatCurrencyNoDecimals(num amountRupees) {
    final int val = amountRupees.toInt();
    final str = val.toString();
    if (str.length <= 3) return '₹$str';

    final lastThree = str.substring(str.length - 3);
    final remaining = str.substring(0, str.length - 3);
    final formattedRemaining = remaining.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{2})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '₹$formattedRemaining,$lastThree';
  }

  String formatCurrencyWithDecimals(num amountRupees) {
    final int whole = amountRupees.floor();
    final int decimal = ((amountRupees - whole) * 100).round();
    final decStr = decimal.toString().padLeft(2, '0');
    final wholeStr = formatCurrencyNoDecimals(whole).replaceFirst('₹', '');
    return '₹$wholeStr.$decStr';
  }

  String formatCurrency(num amountRupees) =>
      formatCurrencyNoDecimals(amountRupees);
}
