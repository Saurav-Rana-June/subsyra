import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subsyra Plans & Pricing Screen.
///
/// Implements the complete Plans & Pricing UI/UX flow from the reference design:
/// - Simulated perspective switcher ("Preview as" for new visitor, starter trial, growth, enterprise).
/// - Dynamic post-transition notification banner (upgrades & scheduled downgrades).
/// - Header section with flexible pricing badge, headline, and billing cadence switcher (with 17% annual discount badge).
/// - 3 Equal-Height Pricing Tier Cards (Starter, Growth with floating Most Popular pill, Enterprise).
/// - Interactive Feature Comparison Matrix with 5 collapsible category groups, tooltips, and checkmarks.
/// - Dark Enterprise Solutions Banner with sales consultation and ROI actions.
/// - Frequently Asked Questions accordion (individual cards with rotating expand/collapse indicators).
/// - Proration & Plan Change Confirmation Modal with live unused credit calculations and tax breakdown.
/// - Enterprise Contact Sales Inquiry Dialog.
///
/// Adheres strictly to clean_code.mdc:
/// - Pure declarative UI extending [GetView<PlanPricingController>].
/// - Zero hardcoded raw hex colors or inline business calculations.
/// - Sourced from [Theme.of], [AppColors], [AppTypography], and [AppRadius].
class PlanPricingScreen extends GetView<PlanPricingController> {
  const PlanPricingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final isTablet = screenWidth > 640 && !isDesktop;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          // Main Scrollable Canvas
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 32 : 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Notice banner after plan modification
                    _buildNoticeBanner(context),

                    // 2. Mobile/Tablet Preview As switcher (desktop has topbar integration)
                    if (!isDesktop) ...[
                      _buildPreviewAsBar(context, isDesktop: false),
                      const SizedBox(height: 20),
                    ],

                    // 3. Header & Billing Switcher
                    _buildHeaderSection(context, isDesktop: isDesktop),
                    const SizedBox(height: 36),

                    // 4. Pricing Tier Cards Grid
                    _buildPlanCardsSection(
                      context,
                      isDesktop: isDesktop,
                      isTablet: isTablet,
                    ),
                    const SizedBox(height: 48),

                    // 5. Compare Plans Matrix
                    _buildComparisonSection(context, isDesktop: isDesktop),
                    const SizedBox(height: 48),

                    // 6. Enterprise Custom Contract Banner
                    _buildEnterpriseBanner(context, isDesktop: isDesktop),
                    const SizedBox(height: 48),

                    // 7. Frequently Asked Questions Accordion
                    _buildFaqSection(context, isDesktop: isDesktop),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ),

          // Overlays / Modals
          Obx(() {
            final modalData = controller.activeModalData;
            if (modalData != null) {
              return _buildPlanChangeModal(context, data: modalData);
            }
            if (controller.showContactSalesModal.value) {
              return _buildContactSalesModal(context);
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Notification Banner (Post Upgrade / Downgrade)
  // ---------------------------------------------------------------------------
  Widget _buildNoticeBanner(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final notice = controller.notice.value;
      if (notice == null) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: CustomInfoBanner(
          title: notice.title,
          description: notice.text,
          iconData: LucideIcons.check,
          iconColor: notice.fg,
          iconBackgroundColor: theme.colorScheme.surface,
          backgroundColor: notice.bg,
          onClose: controller.dismissNotice,
          titleStyle: AppTypography.r14.copyWith(
            fontWeight: FontWeight.w600,
            color: notice.fg,
          ),
          descriptionStyle: AppTypography.r13.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 2. Perspective Simulation ("Preview as")
  // ---------------------------------------------------------------------------
  Widget _buildPreviewAsBar(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      final currentView = controller.viewAs.value;
      const options = [
        ('auto', 'My Account'),
        ('none', 'New visitor'),
        ('starter-trial', 'Starter trial'),
        ('growth', 'Growth'),
        ('enterprise', 'Enterprise'),
      ];

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Preview as',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: options.map((opt) {
                  final isSelected = currentView == opt.$1;
                  return InkWell(
                    onTap: () => controller.setViewAs(opt.$1),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryDark
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        opt.$2,
                        style: AppTypography.r12.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? AppColors.lightSurface
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 3. Header & Billing Frequency Switcher
  // ---------------------------------------------------------------------------
  Widget _buildHeaderSection(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Category Pill
        CustomStatusBadge(
          label: 'Flexible Pricing',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          borderRadius: BorderRadius.circular(AppRadius.chip),
          textStyle: AppTypography.r12.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.warningText,
          ),
        ),
        const SizedBox(height: 16),

        // Headline
        Text(
          'Simple, transparent pricing for growing businesses',
          textAlign: TextAlign.center,
          style: AppTypography.h1.copyWith(
            fontSize: AppScale.font(isDesktop ? 38 : 28),
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            height: 1.2,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 14),

        // Subtitle
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'Choose the plan that fits your stage. Switch or cancel anytime.',
            textAlign: TextAlign.center,
            style: AppTypography.r14Relaxed.copyWith(
              fontSize: AppScale.font(15),
              color: AppColors.textSecondaryLight,
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Cadence Switcher: Monthly vs Yearly with Annual Savings Pill
        Obx(() {
          final isMonth = controller.isMonthly;
          return Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Monthly
                InkWell(
                  onTap: () => controller.setCadence('month'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    decoration: BoxDecoration(
                      color: isMonth
                          ? AppColors.primaryDark
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Monthly',
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isMonth
                            ? AppColors.lightSurface
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                ),

                // Yearly
                InkWell(
                  onTap: () => controller.setCadence('year'),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.fromLTRB(22, 0, 14, 0),
                    decoration: BoxDecoration(
                      color: !isMonth
                          ? AppColors.primaryDark
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Yearly',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: !isMonth
                                ? AppColors.lightSurface
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(width: 10),
                        CustomStatusBadge.success(
                          label: 'Save 17% on Annual Billing',
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          textStyle: AppTypography.r10.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.successText,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Plan Cards Showcase (Equal Heights & Active Status)
  // ---------------------------------------------------------------------------
  Widget _buildPlanCardsSection(
    BuildContext context, {
    required bool isDesktop,
    required bool isTablet,
  }) {
    return Obx(() {
      if (controller.isLoadingPlans.value && controller.apiPlans.isEmpty) {
        return CustomPlanCardLoader.section(
          isDesktop: isDesktop,
          isTablet: isTablet,
        );
      }
      final curIdx = controller.curIdx;
      final isTrial = controller.isTrial;
      final tiers = controller.tiers;

      final cardWidgets = List.generate(tiers.length, (index) {
        final plan = tiers[index];
        final isCurrent = index == curIdx;
        final isPopular = plan.isPopular;

        return _buildSinglePlanCard(
          context,
          plan: plan,
          planIndex: index,
          isCurrent: isCurrent,
          isTrial: isTrial,
          curIdx: curIdx,
          isPopular: isPopular,
        );
      });

      if (isDesktop || isTablet) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: cardWidgets.map((c) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: c,
                ),
              );
            }).toList(),
          ),
        );
      }

      // Mobile Stack
      return Column(
        children: cardWidgets.map((c) {
          return Padding(padding: const EdgeInsets.only(bottom: 24), child: c);
        }).toList(),
      );
    });
  }

  Widget _buildSinglePlanCard(
    BuildContext context, {
    required PlanTierModel plan,
    required int planIndex,
    required bool isCurrent,
    required bool isTrial,
    required int curIdx,
    required bool isPopular,
  }) {
    final theme = Theme.of(context);
    final isMonth = controller.isMonthly;
    final price = controller.getPrice(plan);
    final per = isMonth ? '/ month' : '/ year';
    final savingText = controller.getSavingText(plan);

    // Border determination
    Border border;
    if (isPopular) {
      border = Border.all(color: AppColors.primaryDark, width: 2.0);
    } else if (isCurrent) {
      border = Border.all(color: AppColors.successText, width: 2.0);
    } else {
      border = Border.all(color: theme.colorScheme.outline, width: 1.0);
    }

    // CTA Button determination
    Widget ctaWidget;
    if (curIdx < 0) {
      // New visitor
      if (plan.id == 'enterprise') {
        ctaWidget = CustomOutlinedButton(
          text: 'Contact Sales',
          height: 52,
          isFullWidth: true,
          onPressed: controller.openContactSales,
        );
      } else {
        if (isPopular) {
          ctaWidget = CustomPrimaryButton(
            text: 'Start ${plan.trialDays}-Day Free Trial',
            height: 52,
            isFullWidth: true,
            onPressed: () => controller.openChangeModal(planIndex),
          );
        } else {
          ctaWidget = CustomOutlinedButton(
            text: 'Start ${plan.trialDays}-Day Free Trial',
            height: 52,
            isFullWidth: true,
            onPressed: () => controller.openChangeModal(planIndex),
          );
        }
      }
    } else if (isCurrent) {
      // Active current plan
      ctaWidget = Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        alignment: Alignment.center,
        child: Text(
          'Current Plan',
          style: AppTypography.r14.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryLight,
          ),
        ),
      );
    } else if (planIndex > curIdx) {
      // Upgrade
      final isFilled = isPopular || planIndex == curIdx + 1;
      if (isFilled) {
        ctaWidget = CustomPrimaryButton(
          text: 'Upgrade Plan',
          height: 52,
          isFullWidth: true,
          onPressed: () => controller.openChangeModal(planIndex),
        );
      } else {
        ctaWidget = CustomOutlinedButton(
          text: 'Upgrade Plan',
          height: 52,
          isFullWidth: true,
          onPressed: () => controller.openChangeModal(planIndex),
        );
      }
    } else {
      // Downgrade
      ctaWidget = CustomOutlinedButton(
        text: 'Downgrade Plan',
        height: 52,
        isFullWidth: true,
        onPressed: () => controller.openChangeModal(planIndex),
      );
    }

    final cardBody = CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      backgroundColor: theme.colorScheme.surface,
      border: border,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Icon Box & Optional Status Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      plan.iconData as IconData,
                      size: 20,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  if (isCurrent)
                    CustomStatusBadge(
                      label: isTrial
                          ? 'Free Trial Active'
                          : 'Current Active Plan',
                      backgroundColor: isTrial
                          ? AppColors.infoContainer
                          : AppColors.successContainer,
                      textColor: isTrial
                          ? AppColors.infoText
                          : AppColors.successText,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      textStyle: AppTypography.r11.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isTrial
                            ? AppColors.infoText
                            : AppColors.successText,
                      ),
                    )
                  else
                    const SizedBox(height: 24),
                ],
              ),
              const SizedBox(height: 18),

              // Plan Name & Trial Pill
              Text(
                plan.name,
                style: AppTypography.h3.copyWith(
                  fontSize: AppScale.font(20),
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),

              // Reserved Trial Badge Height for equal alignment
              SizedBox(
                height: 26,
                child: plan.trialDays > 0
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: CustomStatusBadge.info(
                          label: '${plan.trialDays} Days Free Trial',
                          icon: LucideIcons.clock,
                          iconSize: 12,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          borderRadius: BorderRadius.circular(6),
                          textStyle: AppTypography.r11.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.infoText,
                          ),
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 16),

              // Price & Cadence
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      controller.formatCurrencyNoDecimals(price),
                      style: AppTypography.h1.copyWith(
                        fontSize: AppScale.font(34),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      per,
                      style: AppTypography.r14.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),

              // Reserved Annual Saving line
              SizedBox(
                height: 18,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    savingText,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.successText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Plan Description
              Text(
                plan.tagline,
                style: AppTypography.r13.copyWith(
                  color: AppColors.textSecondaryLight,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),

              // Features Checklist
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.lightBorderSubtle),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: plan.features.map((feature) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              LucideIcons.check,
                              size: 14,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              feature,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textPrimaryLight,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),

          // Action Button pinned at bottom
          Padding(padding: const EdgeInsets.only(top: 20), child: ctaWidget),
        ],
      ),
    );

    // Wrap with floating "Most Popular" badge if popular
    if (!isPopular) {
      return cardBody;
    }

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        cardBody,
        Positioned(
          top: -14,
          child: CustomStatusBadge(
            label: 'Most Popular',
            backgroundColor: AppColors.accentOrange,
            textColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            borderRadius: BorderRadius.circular(AppRadius.chip),
            textStyle: AppTypography.r12.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 5. Compare Plans Feature Matrix (Collapsible Groups & Horizontally Scrollable)
  // ---------------------------------------------------------------------------
  Widget _buildComparisonSection(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Obx(() {
      if (controller.isLoadingPlans.value && controller.apiPlans.isEmpty) {
        return CustomPlanComparisonLoader(isDesktop: isDesktop);
      }
      final theme = Theme.of(context);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section Header
          Center(
            child: Column(
              children: [
                Text(
                  'Compare plans',
                  textAlign: TextAlign.center,
                  style: AppTypography.h2.copyWith(
                    fontSize: AppScale.font(26),
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Everything included in each tier. Select a group to collapse it.',
                  textAlign: TextAlign.center,
                  style: AppTypography.r14.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Comparison Table Container
          CustomPrimaryCard(
            backgroundColor: theme.colorScheme.surface,
            borderColor: theme.colorScheme.outline,
            borderRadius: BorderRadius.circular(AppRadius.card),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final tableWidth = constraints.maxWidth > 720.0
                    ? constraints.maxWidth
                    : 720.0;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        // Table Column Headers Row
                        _buildComparisonHeaderRow(context),

                        // Categories & Collapsible Rows
                        ...List.generate(
                          controller.comparisonCategories.length,
                          (idx) {
                            final category =
                                controller.comparisonCategories[idx];
                            return _buildComparisonCategoryGroup(
                              context,
                              category: category,
                              groupIndex: idx,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildComparisonHeaderRow(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colorScheme.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 22,
            child: Text(
              'Features',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(
              'Starter',
              textAlign: TextAlign.center,
              style: AppTypography.r14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Growth',
                  style: AppTypography.r14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(width: 8),
                CustomStatusBadge.warning(
                  label: 'Popular',
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                  textStyle: AppTypography.r10.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.warningText,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(
              'Enterprise',
              textAlign: TextAlign.center,
              style: AppTypography.r14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCategoryGroup(
    BuildContext context, {
    required ComparisonCategoryModel category,
    required int groupIndex,
  }) {
    return Obx(() {
      final isOpen = controller.isGroupOpen(groupIndex);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Category Header Button
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InkWell(
              onTap: () => controller.toggleGroup(groupIndex),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category.name,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    AnimatedRotation(
                      turns: isOpen ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(
                        LucideIcons.chevronDown,
                        size: 14,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Items List when open
          if (isOpen)
            Column(
              children: category.items.map((item) {
                return _buildComparisonItemRow(context, item: item);
              }).toList(),
            ),
        ],
      );
    });
  }

  Widget _buildComparisonItemRow(
    BuildContext context, {
    required ComparisonItemModel item,
  }) {
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightBorderSubtle)),
      ),
      child: Row(
        children: [
          // Label with optional info tooltip
          Expanded(
            flex: 22,
            child: Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      item.name,
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                  if (item.tooltip != null) ...[
                    const SizedBox(width: 8),
                    Tooltip(
                      message: item.tooltip!,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.lightBorder),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'i',
                          style: AppTypography.r11.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Starter
          Expanded(
            flex: 10,
            child: _renderMatrixCell(context, value: item.starter),
          ),

          // Growth
          Expanded(
            flex: 10,
            child: _renderMatrixCell(context, value: item.growth),
          ),

          // Enterprise
          Expanded(
            flex: 10,
            child: _renderMatrixCell(context, value: item.enterprise),
          ),
        ],
      ),
    );
  }

  Widget _renderMatrixCell(BuildContext context, {required String value}) {
    if (value == '—') {
      return Center(
        child: Text(
          '—',
          style: AppTypography.r13.copyWith(color: AppColors.textMutedLight),
        ),
      );
    }

    if (value.startsWith('✓')) {
      final suffix = value.replaceFirst('✓', '').trim();
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.check, size: 16, color: AppColors.successText),
          if (suffix.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text(
              suffix,
              style: AppTypography.r13.copyWith(
                color: AppColors.textPrimaryLight,
              ),
            ),
          ],
        ],
      );
    }

    return Center(
      child: Text(
        value,
        style: AppTypography.r13.copyWith(color: AppColors.textPrimaryLight),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. Enterprise Custom Contract Banner
  // ---------------------------------------------------------------------------
  Widget _buildEnterpriseBanner(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final actions = Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        // Talk to an Expert
        InkWell(
          onTap: controller.openContactSales,
          borderRadius: BorderRadius.circular(AppRadius.input),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            alignment: Alignment.center,
            child: Text(
              'Talk to an Expert',
              style: AppTypography.r14.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),

        // Calculate ROI
        InkWell(
          onTap: () {
            Get.snackbar(
              'ROI Calculator',
              'Subsyra saves an average of 42 engineering hours and ₹1.8L in failed churn recovery per quarter.',
              snackPosition: SnackPosition.TOP,
              backgroundColor: AppColors.primaryDark,
              colorText: AppColors.lightSurface,
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 4),
            );
          },
          borderRadius: BorderRadius.circular(AppRadius.input),
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              color: Colors.transparent,
              border: Border.all(color: AppColors.textSecondaryLight),
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            alignment: Alignment.center,
            child: Text(
              'Calculate ROI',
              style: AppTypography.r14.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.lightSurface,
              ),
            ),
          ),
        ),
      ],
    );

    return CustomPrimaryCard(
      padding: EdgeInsets.all(isDesktop ? 32 : 24),
      backgroundColor: AppColors.primaryDark,
      border: Border.all(color: Colors.transparent, width: 0),
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: isDesktop
          ? Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.shieldCheck,
                    size: 26,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Need a custom contract or high volume?',
                        style: AppTypography.h3.copyWith(
                          fontSize: AppScale.font(22),
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: AppColors.lightSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Custom pricing, a dedicated account manager, tailored SLAs and invoicing against a purchase order.',
                        style: AppTypography.r14Relaxed.copyWith(
                          color: AppColors.textMutedLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                actions,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.accentOrange,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.shieldCheck,
                        size: 22,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Need a custom contract or high volume?',
                        style: AppTypography.h3.copyWith(
                          fontSize: AppScale.font(18),
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightSurface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Custom pricing, a dedicated account manager, tailored SLAs and invoicing against a purchase order.',
                  style: AppTypography.r14Relaxed.copyWith(
                    color: AppColors.textMutedLight,
                  ),
                ),
                const SizedBox(height: 20),
                actions,
              ],
            ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. Frequently Asked Questions Accordion
  // ---------------------------------------------------------------------------
  Widget _buildFaqSection(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      if (controller.isLoadingPlans.value && controller.apiPlans.isEmpty) {
        return const CustomFaqLoader();
      }
      return CustomFaqSection(
        title: 'Frequently Asked Questions',
        titleStyle: AppTypography.h2.copyWith(
          fontSize: AppScale.font(26),
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: AppColors.textPrimaryLight,
        ),
        headerSpacing: 20,
        children: List.generate(controller.faqs.length, (index) {
          final faq = controller.faqs[index];
          final isOpen = controller.isFaqOpen(index);

          return CustomFaqItem(
            question: faq.question,
            answer: faq.answer,
            isOpen: isOpen,
            onToggle: () => controller.toggleFaq(index),
          );
        }),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 8. Plan Change & Proration Preview Modal
  // ---------------------------------------------------------------------------
  Widget _buildPlanChangeModal(
    BuildContext context, {
    required PlanChangeModalData data,
  }) {
    final theme = Theme.of(context);

    return Container(
      color: AppColors.primaryDark.withValues(alpha: 0.45),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: CustomPrimaryCard(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          backgroundColor: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderColor: theme.colorScheme.outline,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title & Subtitle
              Text(
                data.title,
                style: AppTypography.h3.copyWith(
                  fontSize: AppScale.font(20),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                data.subtitle,
                style: AppTypography.r13.copyWith(
                  color: AppColors.textSecondaryLight,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              // Trial Switch Alert Notice if applicable
              if (data.isTrial) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningContainer,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  child: Text(
                    'Switching now ends your free trial. Your new plan starts immediately and is billed in full.',
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.warningText,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Proration Breakdown Box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: data.isLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Column(
                        children: [
                          ...data.lines.map((line) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      line.label,
                                      style: AppTypography.r13.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    line.value,
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color:
                                          line.color ??
                                          AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const Divider(
                            color: AppColors.lightBorder,
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                data.totalLabel,
                                style: AppTypography.r14.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              Text(
                                data.total,
                                style: AppTypography.h3.copyWith(
                                  fontSize: AppScale.font(20),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.3,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),

              // Effective Date indicator
              Row(
                children: [
                  const Icon(
                    LucideIcons.calendar,
                    size: 16,
                    color: AppColors.textSecondaryLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        style: AppTypography.r13,
                        children: [
                          TextSpan(
                            text: 'Effective: ',
                            style: TextStyle(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                          TextSpan(
                            text: data.effective,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: CustomOutlinedButton(
                      text: data.cancelLabel,
                      height: 48,
                      onPressed: controller.closeChangeModal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => CustomPrimaryButton(
                        text: controller.isSubmittingChange.value
                            ? 'Processing...'
                            : data.confirmLabel,
                        height: 48,
                        onPressed:
                            data.isLoading ||
                                controller.isSubmittingChange.value
                            ? null
                            : controller.confirmChange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. Enterprise Contact Sales Modal
  // ---------------------------------------------------------------------------
  Widget _buildContactSalesModal(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: AppColors.primaryDark.withValues(alpha: 0.45),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: CustomPrimaryCard(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(24),
          backgroundColor: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderColor: theme.colorScheme.outline,
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.16),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Contact Enterprise Solutions',
                    style: AppTypography.h3.copyWith(
                      fontSize: AppScale.font(18),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18),
                    onPressed: controller.closeContactSales,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Tell us about your billing scale and custom SLA needs. Our enterprise architect will respond within 2 hours.',
                style: AppTypography.r13.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 20),

              CustomTextField(
                controller: controller.contactNameController,
                label: 'Full Name',
                hintText: 'e.g. Vikram Sharma',
                prefixIconData: LucideIcons.user,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: controller.contactEmailController,
                label: 'Work Email',
                hintText: 'vikram@company.com',
                prefixIconData: LucideIcons.mail,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                controller: controller.contactCompanyController,
                label: 'Company & Estimated Monthly Volume',
                hintText: 'e.g. RazorScale Ltd — ₹50L/month',
                prefixIconData: LucideIcons.building,
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: CustomOutlinedButton(
                      text: 'Cancel',
                      height: 48,
                      onPressed: controller.closeContactSales,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Obx(
                      () => CustomPrimaryButton(
                        text: controller.isSubmittingContact.value
                            ? 'Submitting...'
                            : 'Send Inquiry',
                        height: 48,
                        onPressed: controller.isSubmittingContact.value
                            ? null
                            : controller.submitContactSales,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
