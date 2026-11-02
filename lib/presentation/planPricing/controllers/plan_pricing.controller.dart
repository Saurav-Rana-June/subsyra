import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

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
}

/// Controller managing Plans & Pricing reactive state, simulation previews,
/// proration calculations, cadence switching, FAQ accordion states, and enterprise inquiries.
///
/// Adheres strictly to clean_code.mdc:
/// - Strictly encapsulates business logic and pricing calculations.
/// - Manages text editing controllers with full disposal in [onClose].
/// - Pure reactive state without side-effects in build trees.
class PlanPricingController extends GetxController {
  // ---------------------------------------------------------------------------
  // Reactive State
  // ---------------------------------------------------------------------------

  /// Active billing interval ('month' vs 'year').
  final RxString cadence = 'month'.obs;

  /// Simulated perspective: 'none' (New visitor) | 'starter-trial' | 'growth' | 'enterprise'.
  final RxString viewAs = 'growth'.obs;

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
  }

  @override
  void onClose() {
    contactNameController.dispose();
    contactEmailController.dispose();
    contactCompanyController.dispose();
    contactVolumeController.dispose();
    contactMessageController.dispose();
    super.onClose();
  }

  // ---------------------------------------------------------------------------
  // Static Plan Catalog & Feature Data (Reflected 1-to-1 from design specification)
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
  // Getters & Simulation Resolvers
  // ---------------------------------------------------------------------------
  List<PlanTierModel> get tiers => defaultTiers;
  List<ComparisonCategoryModel> get comparisonCategories =>
      defaultComparisonCategories;
  List<FaqItemModel> get faqs => defaultFaqs;

  bool get isMonthly => cadence.value == 'month';

  /// Resolves simulated active plan index (-1 for new visitor, 0 for starter, 1 for growth, 2 for enterprise).
  int get curIdx {
    switch (viewAs.value) {
      case 'none':
        return -1;
      case 'starter-trial':
        return 0;
      case 'growth':
        return 1;
      case 'enterprise':
        return 2;
      default:
        return 1;
    }
  }

  /// Whether current active perspective is on a free trial.
  bool get isTrial => viewAs.value == 'starter-trial';

  /// Effective price function for plan based on cadence.
  int getPrice(PlanTierModel plan) =>
      isMonthly ? plan.monthPrice : plan.yearPrice;

  String get todayRenewal => isMonthly ? '10.11.2026' : '15.05.2027';
  int get remainingDays => isMonthly ? 16 : 200;
  int get cycleDays => isMonthly ? 31 : 365;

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

  /// Sets the simulated customer perspective ('none', 'starter-trial', 'growth', 'enterprise').
  void setViewAs(String key) {
    viewAs.value = key;
    modalPlanIndex.value = null;
    notice.value = null;
  }

  /// Opens the plan change modal for target tier index.
  void openChangeModal(int planIndex) {
    modalPlanIndex.value = planIndex;
    notice.value = null;
  }

  /// Closes the plan change modal without committing.
  void closeChangeModal() {
    modalPlanIndex.value = null;
  }

  /// Confirms the plan change / proration payment.
  void confirmChange() {
    final targetIndex = modalPlanIndex.value;
    if (targetIndex == null) return;

    final target = tiers[targetIndex];
    final modal = activeModalData;

    modalPlanIndex.value = null;

    if (modal?.kind == 'downgrade') {
      notice.value = PlanPricingNotice(
        bg: AppColors.infoContainer,
        fg: AppColors.infoText,
        title: 'Downgrade scheduled',
        text:
            'Your plan will change to ${target.name} on $todayRenewal. Nothing was charged today.',
      );
    } else {
      final key = target.id == 'starter' ? 'starter-trial' : target.id;
      viewAs.value = key;
      notice.value = PlanPricingNotice(
        bg: AppColors.successContainer,
        fg: AppColors.successText,
        title: 'You are now on ${target.name}',
        text:
            'Your plan was upgraded and the prorated amount has been charged.',
      );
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

  /// Submits the enterprise inquiry form.
  void submitContactSales() async {
    isSubmittingContact.value = true;
    await Future.delayed(const Duration(milliseconds: 650));
    isSubmittingContact.value = false;

    showContactSalesModal.value = false;
    contactNameController.clear();
    contactEmailController.clear();
    contactCompanyController.clear();
    contactVolumeController.clear();
    contactMessageController.clear();

    Get.snackbar(
      'Inquiry Received',
      'Our enterprise solutions architect will reach out within 2 business hours.',
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.primaryDark,
      colorText: AppColors.lightSurface,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
    );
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
