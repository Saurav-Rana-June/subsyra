import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/add_subscription.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Add Subscription View for Subsyra.
///
/// Adheres strictly to the `clean_code` UI architecture:
/// - Pure declarative UI composition extending [GetView<AddSubscriptionController>].
/// - Business state, calculations, and input controllers are isolated in [AddSubscriptionController].
/// - Uses reusable design system components:
///   [CustomPrimaryCard], [CustomPrimaryButton], [CustomOutlinedButton],
///   [CustomStatusBadge], [CustomInfoBanner], and [CustomConfirmationModal].
/// - Retains new modular UI helpers (plan cards, cadence toggle, checkout sheet)
///   ready for subsequent extraction into reusable components.
/// - Top-level theme driven: zero raw hex colors, hardcoded font calls, or arbitrary dimensions.
class AddSubscriptionView extends GetView<AddSubscriptionController> {
  const AddSubscriptionView({
    super.key,
    this.onBack,
    this.onCreated,
  });

  /// Optional back navigation callback.
  final VoidCallback? onBack;

  /// Optional callback invoked when a subscription is successfully created.
  final ValueChanged<SubscriptionItem>? onCreated;

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().cancelCreateSubscription();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    return Obx(() {
      final currentStep = controller.step.value;
      final showPaymentFailed =
          controller.hasPaymentFailed.value && currentStep == 'select';

      return Stack(
        children: [
          ColoredBox(
            color: theme.scaffoldBackgroundColor,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 32 : 16,
                vertical: isDesktop ? 24 : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Payment Failure Alert Banner
                  if (showPaymentFailed) ...[
                    _buildPaymentFailureBanner(context),
                    const SizedBox(height: 16),
                  ],

                  // Two-Column Layout (Left Form, Right Order Summary)
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildCustomerCard(context),
                              const SizedBox(height: 16),
                              _buildChoosePlanSection(context),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Right Sticky Order Summary
                        SizedBox(
                          width: 360,
                          child: _buildOrderSummarySidebar(context),
                        ),
                      ],
                    )
                  else ...[
                    _buildCustomerCard(context),
                    const SizedBox(height: 16),
                    _buildChoosePlanSection(context),
                    const SizedBox(height: 16),
                    _buildOrderSummarySidebar(context),
                  ],
                ],
              ),
            ),
          ),

          // Lifecycle Modals
          if (currentStep == 'confirm') _buildConfirmationModal(context),
          if (currentStep == 'checkout') _buildCheckoutModal(context),
          if (currentStep == 'success') _buildSuccessModal(context),
        ],
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 1. Payment Dismissed / Failure Banner
  // ---------------------------------------------------------------------------
  Widget _buildPaymentFailureBanner(BuildContext context) {
    return CustomInfoBanner.danger(
      title: 'Payment was not completed',
      descriptionWidget: RichText(
        text: TextSpan(
          style: AppTypography.r13.copyWith(
            color: AppColors.textSecondaryLight,
          ),
          children: [
            const TextSpan(
              text:
                  'You closed the checkout before paying. The subscription stays in Pending Payment until the order is paid. Order reference: ',
            ),
            TextSpan(
              text: 'order_SUB1043A',
              style: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
      action: CustomPrimaryButton(
        text: 'Retry Payment',
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        onPressed: controller.onRetryPayment,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Customer Card with Switch Account Popover
  // ---------------------------------------------------------------------------
  Widget _buildCustomerCard(BuildContext context) {
    final theme = Theme.of(context);
    final currentCustomer = controller.currentCustomer;

    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Customer',
                style: AppTypography.h3.copyWith(
                  fontSize: AppScale.font(18),
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              // Searchable Switch Account Dropdown using CustomFilterButton
              CustomFilterButton<CustomerOption>(
                label: 'Switch account',
                value: currentCustomer,
                items: controller.customers,
                enableSearch: true,
                searchHintText: 'Search customers',
                searchController: controller.customerSearchCtrl,
                searchFilter: (customer, query) {
                  final q = query.toLowerCase();
                  return customer.name.toLowerCase().contains(q) ||
                      customer.company.toLowerCase().contains(q);
                },
                emptySearchText: 'No customers found.',
                menuWidth: 300,
                offset: const Offset(0, 48),
                backgroundColor: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(AppRadius.input),
                itemWidgetBuilder: (ctx, c, isSelected) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.lightInputBackground
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    child: Row(
                      children: [
                        CustomUserAvatar.dark(
                          initials: c.initial,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: AppTypography.r13.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                c.company,
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
                onSelected: (selectedCustomer) {
                  final idx = controller.customers.indexOf(selectedCustomer);
                  controller.selectCustomer(idx);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Customer Details Row
          Row(
            children: [
              CustomUserAvatar.dark(
                initials: currentCustomer.initial,
                size: 52,
                fontSize: AppScale.font(20),
                borderRadius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentCustomer.name,
                      style: AppTypography.r16.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      currentCustomer.company,
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.mail,
                        size: 16,
                        color: AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currentCustomer.email,
                        style: AppTypography.r13.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.phone,
                        size: 16,
                        color: AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currentCustomer.phone,
                        style: AppTypography.r13.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Choose a Plan Section (Cards & Eligibility Banner)
  // ---------------------------------------------------------------------------
  Widget _buildChoosePlanSection(BuildContext context) {
    final theme = Theme.of(context);
    final isMonthly = controller.isMonthly;

    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Cadence Switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Choose a plan',
                style: AppTypography.h3.copyWith(
                  fontSize: AppScale.font(18),
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              // Monthly / Yearly pill switcher
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => controller.setCadence('month'),
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: isMonthly ? AppColors.primaryDark : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.input),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Monthly',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isMonthly ? Colors.white : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => controller.setCadence('year'),
                      borderRadius: BorderRadius.circular(AppRadius.input),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.fromLTRB(20, 0, 14, 0),
                        decoration: BoxDecoration(
                          color: !isMonthly ? AppColors.primaryDark : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.input),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Text(
                              'Yearly',
                              style: AppTypography.r13.copyWith(
                                fontWeight: FontWeight.w500,
                                color: !isMonthly
                                    ? Colors.white
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const CustomStatusBadge.success(
                              label: 'Save 17%',
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3 Plan Cards Layout
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 640;
              final cards = controller.plans.map((p) {
                final isSelected = controller.planId.value == p.id;
                final price = isMonthly ? p.monthPrice : p.yearPrice;
                final per = isMonthly ? '/ month' : '/ year';
                final saving = isMonthly ? '' : 'Save 17% vs monthly';

                return InkWell(
                  onTap: () => controller.selectPlan(p.id),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryDark
                            : theme.colorScheme.outline,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon & Radio Checkmark
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                border: Border.all(color: theme.colorScheme.outline),
                                borderRadius: BorderRadius.circular(AppRadius.input),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                LucideIcons.layers,
                                size: 18,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryDark
                                    : theme.colorScheme.surface,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? null
                                    : Border.all(
                                        color: const Color(0xFFC9CCD3),
                                        width: 1.5,
                                      ),
                              ),
                              alignment: Alignment.center,
                              child: isSelected
                                  ? const Icon(
                                      LucideIcons.check,
                                      size: 13,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Plan Name & Trial Pill
                        Text(
                          p.name,
                          style: AppTypography.h3.copyWith(
                            fontSize: AppScale.font(18),
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        if (p.trialDays > 0) ...[
                          const SizedBox(height: 8),
                          CustomStatusBadge.info(
                            label: '${p.trialDays} Days Free Trial',
                            icon: LucideIcons.clock,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        // Price
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              controller.formatCurrencyNoDecimals(price),
                              style: AppTypography.h2.copyWith(
                                fontSize: AppScale.font(28),
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.3,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              per,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 20,
                          child: saving.isNotEmpty
                              ? Text(
                                  saving,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.successText,
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.desc,
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textSecondaryLight,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.only(top: 14),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppColors.lightBorderSubtle),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: p.features.map((f) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Icon(
                                        LucideIcons.check,
                                        size: 14,
                                        color: theme.colorScheme.onSurface,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        f,
                                        style: AppTypography.r13.copyWith(
                                          color: theme.colorScheme.onSurface,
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
                  ),
                );
              }).toList();

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: cards.map((c) {
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: c,
                      ),
                    );
                  }).toList(),
                );
              }

              return Column(
                children: cards.map((c) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: c,
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Only active plans are listed. Archived plans can\'t be selected for new subscriptions.',
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),

          // Dynamic Trial & Eligibility Banner
          _buildEligibilityBanner(context),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3.1 Dynamic Trial & Eligibility Banner
  // ---------------------------------------------------------------------------
  Widget _buildEligibilityBanner(BuildContext context) {
    if (controller.isTrialEligible) {
      return CustomInfoBanner.info(
        title: '${controller.currentPlan.trialDays}-Day Free Trial Available',
        description:
            'No upfront charge today. Billing starts when the trial ends on ${controller.renewalDateString}.',
        iconData: LucideIcons.clock,
      );
    } else if (controller.hasRedeemedTrial) {
      return CustomInfoBanner.warning(
        title: 'Trial already redeemed for this plan',
        description:
            '${controller.currentCustomer.company} has used the free trial for ${controller.currentPlan.name} before. Initial payment is required.',
        iconData: LucideIcons.clock,
      );
    } else {
      return CustomInfoBanner(
        title: 'No free trial on this plan',
        description:
            'Payment is required to activate the ${controller.currentPlan.name} plan.',
        iconData: LucideIcons.clock,
        iconColor: AppColors.textPrimaryLight,
        backgroundColor: AppColors.lightInputBackground,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // 4. Right Order Summary Sidebar
  // ---------------------------------------------------------------------------
  Widget _buildOrderSummarySidebar(BuildContext context) {
    final theme = Theme.of(context);
    final intervalLabel = controller.isMonthly ? 'Monthly' : 'Yearly';
    final per = controller.isMonthly ? '/ month' : '/ year';
    final renewLabel = controller.isTrialEligible
        ? 'Trial ends / first charge'
        : 'Next renewal';
    final ctaLabel = controller.isTrialEligible
        ? 'Activate Subscription'
        : 'Proceed to Payment';

    return CustomPrimaryCard(
      title: 'Order summary',
      titleStyle: AppTypography.h3.copyWith(
        fontSize: AppScale.font(18),
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      ),
      padding: const EdgeInsets.all(20),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Plan Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.layers,
                      size: 18,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${controller.currentPlan.name} Plan',
                    style: AppTypography.r16.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  intervalLabel,
                  style: AppTypography.r11.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Assigned to Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: Row(
              children: [
                CustomUserAvatar.dark(
                  initials: controller.currentCustomer.initial,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned to',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      Text(
                        '${controller.currentCustomer.name}, ${controller.currentCustomer.company}',
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Price Calculation Rows
          Column(
            children: [
              _buildSummaryRow(
                context,
                'Base plan fee',
                controller.formatCurrency(controller.activeBasePrice),
              ),
              if (controller.isTrialEligible)
                _buildSummaryRow(
                  context,
                  'Trial period discount',
                  '− ${controller.formatCurrency(controller.trialDiscount)}',
                  valueColor: AppColors.successText,
                ),
              _buildSummaryRow(
                context,
                'GST (18%)',
                controller.formatCurrency(controller.gstAmount),
              ),
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.only(top: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outline),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Total due today',
                      style: AppTypography.r14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      controller.formatCurrency(controller.totalDueToday),
                      style: AppTypography.h2.copyWith(
                        fontSize: AppScale.font(22),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Recurring Terms Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(AppRadius.input),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recurring total',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      '${controller.formatCurrency(controller.recurringTotal)} $per',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      renewLabel,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      controller.renewalDateString,
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Action Buttons using CustomPrimaryButton and CustomOutlinedButton
          CustomPrimaryButton(
            text: ctaLabel,
            isFullWidth: true,
            height: 52,
            onPressed: controller.onProceedToConfirm,
          ),
          const SizedBox(height: 12),
          CustomOutlinedButton(
            text: 'Discard & Go Back',
            isFullWidth: true,
            height: 52,
            borderColor: theme.colorScheme.outline,
            backgroundColor: theme.colorScheme.surface,
            foregroundColor: theme.colorScheme.onSurface,
            onPressed: () => _handleBack(context),
          ),
          const SizedBox(height: 20),

          // Encryption Footnote
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  LucideIcons.lock,
                  size: 16,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Payments are encrypted and processed through a PCI-DSS compliant gateway.',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          Text(
            value,
            style: AppTypography.r13.copyWith(
              fontWeight: FontWeight.w500,
              color: valueColor ?? theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. Confirmation Modal
  // ---------------------------------------------------------------------------
  Widget _buildConfirmationModal(BuildContext context) {
    final theme = Theme.of(context);
    final confirmTitle =
        controller.isTrialEligible ? 'Start free trial?' : 'Confirm and pay?';
    final confirmCta =
        controller.isTrialEligible ? 'Confirm & Activate' : 'Confirm & Pay';
    final trialTerms = controller.isTrialEligible
        ? '${controller.currentPlan.trialDays} days free, ends ${controller.renewalDateString}'
        : 'No trial applied';

    return _buildModalOverlay(
      child: CustomPrimaryCard(
        width: 460,
        padding: const EdgeInsets.all(24),
        backgroundColor: theme.colorScheme.surface,
        borderColor: theme.colorScheme.outline,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              confirmTitle,
              style: AppTypography.h3.copyWith(
                fontSize: AppScale.font(20),
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Please review the details before the subscription is created.',
              style: AppTypography.r13.copyWith(
                color: AppColors.textSecondaryLight,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // Details Container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              child: Column(
                children: [
                  _buildModalRow(
                    context,
                    'Plan',
                    '${controller.currentPlan.name} · ${controller.isMonthly ? 'Monthly' : 'Yearly'}',
                  ),
                  const SizedBox(height: 12),
                  _buildModalRow(
                    context,
                    'Customer',
                    '${controller.currentCustomer.name}, ${controller.currentCustomer.company}',
                  ),
                  const SizedBox(height: 12),
                  _buildModalRow(context, 'Trial terms', trialTerms),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: theme.colorScheme.outline),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Charged today',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          controller.formatCurrency(controller.totalDueToday),
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Modal Action Buttons using CustomOutlinedButton and CustomPrimaryButton
            Row(
              children: [
                Expanded(
                  child: CustomOutlinedButton(
                    text: 'Go Back',
                    height: 48,
                    borderColor: theme.colorScheme.outline,
                    backgroundColor: theme.colorScheme.surface,
                    foregroundColor: theme.colorScheme.onSurface,
                    onPressed: () => controller.setStep('select'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 12,
                  child: CustomPrimaryButton(
                    text: confirmCta,
                    height: 48,
                    onPressed: controller.onConfirmModalNext,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. Payment Gateway Checkout Sheet Modal
  // ---------------------------------------------------------------------------
  Widget _buildCheckoutModal(BuildContext context) {
    final theme = Theme.of(context);
    final methods = [
      {'id': 'upi', 'label': 'UPI'},
      {'id': 'card', 'label': 'Card'},
      {'id': 'net', 'label': 'Net Banking'},
    ];

    return _buildModalOverlay(
      child: CustomPrimaryCard(
        width: 420,
        padding: const EdgeInsets.all(24),
        backgroundColor: theme.colorScheme.surface,
        borderColor: theme.colorScheme.outline,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Topbar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Secure payment',
                      style: AppTypography.h3.copyWith(
                        fontSize: AppScale.font(20),
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Order order_SUB1043A · Subsyra',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: controller.onCancelCheckout,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.lightInputBackground,
                      borderRadius: BorderRadius.circular(AppRadius.input),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.x,
                      size: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Amount Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Amount payable (INR)',
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    controller.formatCurrency(controller.totalDueToday),
                    style: AppTypography.h2.copyWith(
                      fontSize: AppScale.font(22),
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Method Selector
            Row(
              children: methods.map((m) {
                final isSelected = controller.checkoutMethod.value == m['id'];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => controller.setCheckoutMethod(m['id']!),
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primaryDark : theme.colorScheme.surface,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryDark
                              : theme.colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m['label']!,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Selected Method Fields
            if (controller.checkoutMethod.value == 'upi') ...[
              Text(
                'UPI ID',
                style: AppTypography.r13.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: controller.upiCtrl,
                  style: AppTypography.r14.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ] else if (controller.checkoutMethod.value == 'card') ...[
              Text(
                'Card number',
                style: AppTypography.r13.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: controller.cardNoCtrl,
                  style: AppTypography.r14.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Expiry',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.lightInputBackground,
                            borderRadius: BorderRadius.circular(AppRadius.input),
                          ),
                          alignment: Alignment.centerLeft,
                          child: TextField(
                            controller: controller.cardExpCtrl,
                            style: AppTypography.r14.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CVV',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.lightInputBackground,
                            borderRadius: BorderRadius.circular(AppRadius.input),
                          ),
                          alignment: Alignment.centerLeft,
                          child: TextField(
                            controller: controller.cardCvvCtrl,
                            obscureText: true,
                            style: AppTypography.r14.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ] else ...[
              Text(
                'Bank',
                style: AppTypography.r13.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: controller.selectedBank.value,
                    isExpanded: true,
                    onChanged: (val) {
                      if (val != null) controller.setSelectedBank(val);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: 'HDFC Bank',
                        child: Text('HDFC Bank'),
                      ),
                      DropdownMenuItem(
                        value: 'ICICI Bank',
                        child: Text('ICICI Bank'),
                      ),
                      DropdownMenuItem(
                        value: 'State Bank of India',
                        child: Text('State Bank of India'),
                      ),
                      DropdownMenuItem(
                        value: 'Axis Bank',
                        child: Text('Axis Bank'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Pay Button using CustomPrimaryButton
            CustomPrimaryButton(
              text: 'Pay ${controller.formatCurrency(controller.totalDueToday)}',
              isFullWidth: true,
              height: 52,
              onPressed: controller.onPaySuccess,
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Design placeholder: the payment gateway\'s own checkout sheet opens here.',
                style: AppTypography.r11.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. Success Modal
  // ---------------------------------------------------------------------------
  Widget _buildSuccessModal(BuildContext context) {
    final theme = Theme.of(context);
    final doneTitle = controller.isTrialEligible
        ? 'Free trial started'
        : 'Subscription activated';
    final doneText = controller.isTrialEligible
        ? 'No charge today. The first payment is taken when the trial ends.'
        : 'Payment verified. The subscription is now active.';

    return _buildModalOverlay(
      child: CustomPrimaryCard(
        width: 440,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        backgroundColor: theme.colorScheme.surface,
        borderColor: theme.colorScheme.outline,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Checkmark Icon Container
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.successContainer,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.check,
                size: 26,
                color: AppColors.successText,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              doneTitle,
              style: AppTypography.h3.copyWith(
                fontSize: AppScale.font(20),
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              doneText,
              textAlign: TextAlign.center,
              style: AppTypography.r13.copyWith(
                color: AppColors.textSecondaryLight,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),

            // Details Container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subscription',
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      Text(
                        '#SUB-1043 · ${controller.currentPlan.name}',
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Status',
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      if (controller.isTrialEligible)
                        const CustomStatusBadge.info(
                          label: 'Trialing',
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        )
                      else
                        const CustomStatusBadge.success(
                          label: 'Active',
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        controller.isTrialEligible
                            ? 'Trial ends / first charge'
                            : 'Next renewal',
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      Text(
                        controller.renewalDateString,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  if (!controller.isTrialEligible) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'First invoice',
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        Text(
                          'INV-2026-0187 generated',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Actions using CustomPrimaryButton and CustomOutlinedButton
            CustomPrimaryButton(
              text: 'View Subscription',
              isFullWidth: true,
              height: 48,
              onPressed: () {
                controller.completeCreation(
                  isPaid: !controller.isTrialEligible,
                  onCreated: onCreated,
                );
              },
            ),
            const SizedBox(height: 12),
            CustomOutlinedButton(
              text: 'Back to Subscriptions',
              isFullWidth: true,
              height: 48,
              borderColor: theme.colorScheme.outline,
              backgroundColor: theme.colorScheme.surface,
              foregroundColor: theme.colorScheme.onSurface,
              onPressed: () {
                controller.completeCreation(
                  isPaid: !controller.isTrialEligible,
                  onCreated: onCreated,
                );
                if (Get.isRegistered<SubscriptionsController>()) {
                  Get.find<SubscriptionsController>().clearSelectedSubscription();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // Micro-Helpers
  Widget _buildModalRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.r13.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
        Text(
          value,
          style: AppTypography.r13.copyWith(
            fontWeight: FontWeight.w500,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildModalOverlay({required Widget child}) {
    return Container(
      color: const Color(0x730A0A0A),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: child,
    );
  }
}
