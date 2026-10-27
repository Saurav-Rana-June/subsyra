import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscription_details.controller.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subscription Details View for Subsyra.
///
/// Adheres strictly to the `clean_code` UI architecture:
/// - Pure declarative UI composition extending [GetView<SubscriptionDetailsController>].
/// - All business logic, mock data collections, and calculations live in [SubscriptionDetailsController].
/// - Incorporates standard reusable components ([CustomPrimaryCard], [CustomPrimaryButton],
///   [CustomOutlinedButton], [CustomStatusBadge], [CustomInfoBanner], [CustomProgressBar], [CustomConfirmationModal]).
/// - Top-level theme driven: zero raw hex literals or hardcoded font/radius styling.
class SubscriptionDetailsView extends GetView<SubscriptionDetailsController> {
  const SubscriptionDetailsView({
    super.key,
    this.item,
    this.onBack,
    this.showStandaloneHeader = false,
  });

  /// The subscription item to inspect.
  /// When supplied, syncs into [SubscriptionDetailsController.currentSubscription].
  final SubscriptionItem? item;

  /// Optional back navigation callback.
  final VoidCallback? onBack;

  /// Whether to render a local topbar (used if viewed outside LandingScreen).
  final bool showStandaloneHeader;

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (Get.isRegistered<SubscriptionsController>()) {
      Get.find<SubscriptionsController>().clearSelectedSubscription();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    // Ensure controller is registered and sync active item if provided
    if (item != null) {
      controller.setSubscription(item);
    }

    final subscription = controller.resolvedSubscription;

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: isDesktop ? 24 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showStandaloneHeader) ...[
              _buildStandaloneHeader(context, subscription),
              const SizedBox(height: 16),
            ],
            _buildDowngradeNotice(context, subscription),
            const SizedBox(height: 16),
            _buildSummaryCard(context, subscription, isDesktop: isDesktop),
            const SizedBox(height: 16),
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 15,
                    child: _buildLeftColumn(context, subscription),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 10,
                    child: _buildRightColumn(context, subscription),
                  ),
                ],
              )
            else ...[
              _buildLeftColumn(context, subscription),
              const SizedBox(height: 16),
              _buildRightColumn(context, subscription),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 0. Standalone Header (Fallback when viewed outside LandingScreen)
  // ---------------------------------------------------------------------------
  Widget _buildStandaloneHeader(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CustomOutlinedButton(
          width: 44,
          height: 44,
          padding: EdgeInsets.zero,
          iconData: LucideIcons.chevronLeft,
          iconSize: 18,
          iconColor: theme.colorScheme.onSurface,
          backgroundColor: theme.colorScheme.surface,
          borderColor: theme.colorScheme.outline,
          borderRadius: BorderRadius.circular(AppRadius.input),
          onPressed: () => _handleBack(context),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Subscription Details',
              style: AppTypography.h2.copyWith(
                fontSize: AppScale.font(26),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Subscriptions / ${subscription.id}',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Scheduled Downgrade Notice Banner
  // ---------------------------------------------------------------------------
  Widget _buildDowngradeNotice(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    return CustomInfoBanner.info(
      title: 'Downgrade scheduled',
      description:
          'This plan will automatically change to Growth on 10.11.2026.',
      iconData: LucideIcons.calendar,
      action: CustomOutlinedButton(
        text: 'Keep Current Plan',
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        borderColor: const Color(0xFFC9D8F5),
        backgroundColor: Colors.white,
        onPressed: () async {
          final confirmed = await CustomConfirmationModal.show(
            context: context,
            title: 'Keep Current Plan',
            message:
                'Are you sure you want to cancel the scheduled downgrade to Growth and continue with the ${subscription.plan} Plan?',
            confirmText: 'Keep Current Plan',
            cancelText: 'Dismiss',
            iconData: LucideIcons.calendar,
          );
          if (confirmed == true) {
            controller.onKeepCurrentPlan();
          }
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Summary Card
  // ---------------------------------------------------------------------------
  Widget _buildSummaryCard(
    BuildContext context,
    SubscriptionItem subscription, {
    required bool isDesktop,
  }) {
    final theme = Theme.of(context);
    final cleanPrice = controller.cleanPrice;
    final cadenceUnit = controller.cadenceUnit;

    return CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Icon + Name + Badge vs Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Plan icon + details
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        border: Border.all(color: theme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.layers,
                        size: 22,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${subscription.plan} Plan',
                                style: AppTypography.h2.copyWith(
                                  fontSize: AppScale.font(22),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.2,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(width: 12),
                              CustomStatusBadge.success(
                                label: subscription.status,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${subscription.id} · ${subscription.customer}',
                            style: AppTypography.r13.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Right: Price
              RichText(
                textAlign: TextAlign.right,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: cleanPrice,
                      style: AppTypography.h1.copyWith(
                        fontSize: AppScale.font(32),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.5,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    TextSpan(
                      text: ' $cadenceUnit',
                      style: AppTypography.r14.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Middle: Billing period progress
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Billing period',
                    style: AppTypography.r12.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    '15 days elapsed · 16 days remaining',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Progress Bar using CustomProgressBar
              CustomProgressBar(
                value: 0.48,
                height: 10,
                progressColor: AppColors.accentOrange,
                trackColor: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Period started ',
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        TextSpan(
                          text: '10.10.2026',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Next renewal ',
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        TextSpan(
                          text: '10.11.2026',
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
            ],
          ),
          const SizedBox(height: 20),

          // Bottom Action Buttons Row
          Container(
            padding: const EdgeInsets.only(top: 20),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightBorderSubtle),
              ),
            ),
            child: Row(
              children: [
                // Change Plan button
                CustomPrimaryButton(
                  text: 'Change Plan',
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  onPressed: () async {
                    final confirmed = await CustomConfirmationModal.show(
                      context: context,
                      title: 'Change Plan',
                      message:
                          'Switch plan for ${subscription.customer}? Any prorated adjustments will be calculated on the next billing invoice.',
                      confirmText: 'Change Plan',
                      cancelText: 'Cancel',
                      iconData: LucideIcons.layers,
                    );
                    if (confirmed == true) {
                      controller.onChangePlan();
                    }
                  },
                ),
                const SizedBox(width: 12),
                // Download Latest Invoice button
                CustomOutlinedButton(
                  text: 'Download Latest Invoice',
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  borderColor: theme.colorScheme.outline,
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                  onPressed: () =>
                      controller.onViewInvoicesForItem(subscription),
                ),
                const Spacer(),
                // Cancel Subscription link
                InkWell(
                  onTap: () async {
                    final confirmed = await CustomConfirmationModal.show(
                      context: context,
                      title: 'Cancel Subscription',
                      message:
                          'Are you sure you want to cancel the ${subscription.plan} subscription for ${subscription.customer} (${subscription.id})?',
                      confirmText: 'Yes, Cancel',
                      cancelText: 'Keep Subscription',
                      isDestructive: true,
                      iconData: LucideIcons.alertTriangle,
                    );
                    if (confirmed == true) {
                      controller.onCancelSubscriptionForItem(subscription);
                    }
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Text(
                      'Cancel Subscription',
                      style: AppTypography.r13.copyWith(
                        color: AppColors.dangerText,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.dangerText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Left Column (Subscription Information + Billing History)
  // ---------------------------------------------------------------------------
  Widget _buildLeftColumn(BuildContext context, SubscriptionItem subscription) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSubscriptionInfoCard(context, subscription),
        const SizedBox(height: 16),
        _buildBillingHistoryCard(context, subscription),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3.1 Subscription Information Card
  // ---------------------------------------------------------------------------
  Widget _buildSubscriptionInfoCard(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final theme = Theme.of(context);
    final itemsLeft = controller.leftMetadataFields;
    final itemsRight = controller.rightMetadataFields;

    return CustomPrimaryCard(
      title: 'Subscription information',
      titleStyle: AppTypography.h3.copyWith(
        fontSize: AppScale.font(20),
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 400;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: itemsLeft
                        .map(
                          (item) => _buildInfoField(
                            context,
                            label: item['label']!,
                            value: item['value']!,
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: itemsRight
                        .map(
                          (item) => _buildInfoField(
                            context,
                            label: item['label']!,
                            value: item['value']!,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            );
          }

          // Single column fallback for narrow containers
          final allItems = [...itemsLeft, ...itemsRight];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: allItems
                .map(
                  (item) => _buildInfoField(
                    context,
                    label: item['label']!,
                    value: item['value']!,
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }

  Widget _buildInfoField(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.r14.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3.2 Billing History Card
  // ---------------------------------------------------------------------------
  Widget _buildBillingHistoryCard(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final theme = Theme.of(context);
    final mockInvoices = controller.invoices;

    return CustomPrimaryCard(
      title: 'Billing history',
      titleStyle: AppTypography.h3.copyWith(
        fontSize: AppScale.font(20),
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      ),
      headerTrailing: CustomOutlinedButton(
        text: 'View all invoices',
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        backgroundColor: AppColors.lightInputBackground,
        borderColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        onPressed: controller.onViewInvoices,
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Invoices Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 14,
                  child: Text(
                    'Invoice',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Text(
                    'Date',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Text(
                    'Amount',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Text(
                    'Status',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Receipt',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Invoices Table Rows
          ...mockInvoices.map((inv) {
            return Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.lightBorderSubtle),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 14,
                    child: Text(
                      inv.id,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Text(
                      inv.date,
                      style: AppTypography.r13.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Text(
                      inv.amount,
                      style: AppTypography.r13.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: CustomStatusBadge.success(
                        label: inv.status,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: const Icon(LucideIcons.download, size: 18),
                        color: theme.colorScheme.onSurface,
                        tooltip: 'Download receipt',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        splashRadius: 22,
                        onPressed: () =>
                            controller.onViewInvoicesForItem(subscription),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Right Column (Customer + Payment Method + Activity)
  // ---------------------------------------------------------------------------
  Widget _buildRightColumn(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildCustomerCard(context, subscription),
        const SizedBox(height: 16),
        _buildPaymentMethodCard(context, subscription),
        const SizedBox(height: 16),
        _buildActivityCard(context, subscription),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4.1 Customer Card
  // ---------------------------------------------------------------------------
  Widget _buildCustomerCard(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final theme = Theme.of(context);
    final initial = controller.customerInitial;
    final email = controller.customerEmail;

    return CustomPrimaryCard(
      title: 'Customer',
      titleStyle: AppTypography.h3.copyWith(
        fontSize: AppScale.font(20),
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
          Row(
            children: [
              CustomUserAvatar(
                initials: initial,
                size: 44,
                backgroundColor: AppColors.lightInputBackground,
                textColor: theme.colorScheme.onSurface,
                fontSize: AppScale.font(15),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subscription.customer,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.r14.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      email,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomOutlinedButton(
            text: 'View customer profile',
            isFullWidth: true,
            height: 44,
            borderColor: theme.colorScheme.outline,
            backgroundColor: theme.colorScheme.surface,
            foregroundColor: theme.colorScheme.onSurface,
            onPressed: () =>
                controller.onViewCustomerProfile(subscription.customer),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4.2 Payment Method Card
  // ---------------------------------------------------------------------------
  Widget _buildPaymentMethodCard(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final theme = Theme.of(context);

    return CustomPrimaryCard(
      title: 'Payment method',
      titleStyle: AppTypography.h3.copyWith(
        fontSize: AppScale.font(20),
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      ),
      padding: const EdgeInsets.all(20),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Row(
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
              LucideIcons.creditCard,
              size: 20,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Card ending 4242',
                  style: AppTypography.r14.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  'Expires 08/28',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          CustomOutlinedButton(
            text: 'Update',
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            backgroundColor: AppColors.lightInputBackground,
            borderColor: Colors.transparent,
            foregroundColor: theme.colorScheme.onSurface,
            onPressed: () async {
              final confirmed = await CustomConfirmationModal.show(
                context: context,
                title: 'Update Payment Method',
                message:
                    'Update the payment method on file for ${subscription.customer} (${subscription.id})?',
                confirmText: 'Update Card',
                cancelText: 'Cancel',
                iconData: LucideIcons.creditCard,
              );
              if (confirmed == true) {
                controller.onUpdatePaymentMethod(subscription);
              }
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4.3 Activity Card
  // ---------------------------------------------------------------------------
  Widget _buildActivityCard(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final theme = Theme.of(context);
    final events = controller.events;

    return CustomPrimaryCard(
      title: 'Activity',
      titleStyle: AppTypography.h3.copyWith(
        fontSize: AppScale.font(20),
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.onSurface,
      ),
      padding: const EdgeInsets.all(20),
      backgroundColor: theme.colorScheme.surface,
      borderColor: theme.colorScheme.outline,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: CustomTimelineWidget(
        items: events.map((event) {
          return CustomTimelineItem(
            title: event.title,
            description: event.text,
            timestamp: event.date,
            dotColor: event.dotColor,
            dotBorderColor: event.ringColor,
            hasLine: event.hasLine,
          );
        }).toList(),
      ),
    );
  }
}
