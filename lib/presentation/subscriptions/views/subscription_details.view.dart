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
/// - Live data sync, calculations, and lifecycle mutations live in [SubscriptionDetailsController].
/// - Incorporates standard reusable components ([CustomPrimaryCard], [CustomPrimaryButton],
///   [CustomOutlinedButton], [CustomStatusBadge], [CustomInfoBanner], [CustomProgressBar],
///   [CustomConfirmationModal], [CustomModalWidget]).
class SubscriptionDetailsView extends GetView<SubscriptionDetailsController> {
  const SubscriptionDetailsView({
    super.key,
    this.item,
    this.onBack,
    this.showStandaloneHeader = false,
  });

  /// The subscription item to inspect.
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

    // Sync active item cleanly outside the synchronous build phase
    if (item != null &&
        (controller.currentSubscription.value?.id != item!.id ||
            controller.currentSubscription.value?.subscriptionId !=
                item!.subscriptionId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.setSubscription(item);
      });
    }

    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Obx(() {
        final subscription =
            controller.currentSubscription.value ??
            item ??
            controller.resolvedSubscription;

        return RefreshIndicator(
          onRefresh: () async {
            final id = subscription.subscriptionId;
            if (id != null) {
              await controller.fetchDetails(id);
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.isLoadingDetails.value) ...[
                  const LinearProgressIndicator(minHeight: 2),
                  const SizedBox(height: 12),
                ],
                if (showStandaloneHeader) ...[
                  _buildStandaloneHeader(context, subscription),
                  const SizedBox(height: 16),
                ],
                if (controller.detailsError.value != null) ...[
                  _buildErrorNotice(context, subscription),
                  const SizedBox(height: 16),
                ],
                if (controller.hasScheduledDowngrade) ...[
                  _buildDowngradeNotice(context, subscription),
                  const SizedBox(height: 16),
                ],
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
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // 0. Standalone Header & Error Banner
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

  Widget _buildErrorNotice(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    return CustomInfoBanner.danger(
      title: 'Could not refresh subscription details',
      description: controller.detailsError.value ?? '',
      action: CustomOutlinedButton(
        text: 'Retry',
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        onPressed: () {
          if (subscription.subscriptionId != null) {
            controller.fetchDetails(subscription.subscriptionId!);
          }
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Scheduled Downgrade Notice Banner
  // ---------------------------------------------------------------------------
  Widget _buildDowngradeNotice(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    final targetPlan = subscription.pendingPlanName ?? 'Growth';
    return CustomInfoBanner.info(
      title: 'Downgrade scheduled',
      description: controller.scheduledDowngradeDescription,
      iconData: LucideIcons.calendar,
      action: CustomOutlinedButton(
        text: 'Keep Current Plan',
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        borderColor: AppColors.lightBorder,
        backgroundColor: AppColors.lightSurface,
        onPressed: () async {
          final confirmed = await CustomConfirmationModal.show(
            context: context,
            title: 'Keep Current Plan',
            message:
                'Are you sure you want to cancel the scheduled downgrade to $targetPlan and continue with the ${subscription.plan} Plan?',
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
    final isCancelledOrExpired =
        subscription.status == 'Cancelled' ||
        subscription.status == 'Expired' ||
        subscription.cancelAtPeriodEnd;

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
                              Flexible(
                                child: Text(
                                  subscription.plan.toLowerCase().contains('plan')
                                      ? subscription.plan
                                      : '${subscription.plan} Plan',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.h2.copyWith(
                                    fontSize: AppScale.font(22),
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.2,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              _buildStatusBadge(subscription.status),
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

          // Middle: Dynamic Billing period progress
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
                    controller.periodStatsText,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              CustomProgressBar(
                value: controller.periodProgressFactor,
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
                          text: controller.periodStartText,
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
                          text: controller.periodNextText,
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
                CustomOutlinedButton(
                  text: 'Download Latest Invoice',
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  borderColor: theme.colorScheme.outline,
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                  onPressed: () => controller.openInvoiceReceipt(context),
                ),
                const Spacer(),
                if (subscription.status == 'Cancelled' ||
                    subscription.cancelAtPeriodEnd)
                  CustomTextButton(
                    text: 'Reactivate Subscription',
                    onPressed: () async {
                      final confirmed = await CustomConfirmationModal.show(
                        context: context,
                        title: 'Reactivate Subscription',
                        message:
                            'Restore auto-renewal for ${subscription.customer} (${subscription.id})?',
                        confirmText: 'Reactivate',
                        cancelText: 'Cancel',
                        iconData: LucideIcons.refreshCw,
                      );
                      if (confirmed == true) {
                        controller.onReactivateSubscription(subscription);
                      }
                    },
                    foregroundColor: AppColors.successText,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    underline: true,
                    fontWeight: FontWeight.w500,
                  )
                else if (!isCancelledOrExpired)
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

  Widget _buildStatusBadge(String status) {
    switch (status) {
      case 'Active':
      case 'Paid':
        return CustomStatusBadge.success(
          label: status,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        );
      case 'Trialing':
        return const CustomStatusBadge.info(
          label: 'Trialing',
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        );
      case 'Past Due':
      case 'Failed':
        return CustomStatusBadge.danger(
          label: status,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        );
      case 'Paused':
      case 'Pending':
      case 'Pending Payment':
        return CustomStatusBadge.warning(
          label: status,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        );
      case 'Cancelled':
        return const CustomStatusBadge(
          label: 'Cancelled',
          backgroundColor: AppColors.lightInputBackground,
          textColor: AppColors.textSecondaryLight,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        );
      case 'Expired':
        return const CustomStatusBadge(
          label: 'Expired',
          backgroundColor: AppColors.primaryCharcoal,
          textColor: AppColors.lightSurface,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        );
      default:
        return CustomStatusBadge.fromStatus(status);
    }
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
    final invoiceRows = controller.invoices;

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
      child: CustomPaginatedTable(
        minTableWidth: 580.0,
        showFooter: false,
        emptyState: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: Text(
              'No billing invoices generated for this subscription yet.',
              style: AppTypography.r13.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
        ),
        columns: const [
          CustomTableColumn(label: 'Invoice', flex: 14),
          CustomTableColumn(label: 'Date', flex: 10),
          CustomTableColumn(label: 'Amount', flex: 10),
          CustomTableColumn(label: 'Status', flex: 10),
          CustomTableColumn(
            label: 'Receipt',
            flex: 6,
            alignment: Alignment.centerRight,
            headerAlignment: TextAlign.right,
          ),
        ],
        rows: invoiceRows.map((inv) {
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
                    child: _buildStatusBadge(inv.status),
                  ),
                ),
                Expanded(
                  flex: 6,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      icon: const Icon(LucideIcons.download, size: 18),
                      color: theme.colorScheme.onSurface,
                      tooltip: 'View & download receipt',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      splashRadius: 22,
                      onPressed: () =>
                          controller.openInvoiceReceipt(context, record: inv),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
        currentPage: 0,
        totalPages: 0,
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
                  controller.paymentMethodTitle,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.r14.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  controller.paymentMethodSubtitle,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CustomOutlinedButton(
            text: 'Update',
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            backgroundColor: AppColors.lightInputBackground,
            borderColor: Colors.transparent,
            foregroundColor: theme.colorScheme.onSurface,
            onPressed: () => _openUpdatePaymentMethodModal(context, subscription),
          ),
        ],
      ),
    );
  }

  Future<void> _openUpdatePaymentMethodModal(
    BuildContext context,
    SubscriptionItem subscription,
  ) async {
    controller.preparePaymentMethodForm();

    await CustomModalWidget.show(
      context: context,
      builder: (modalContext, close) {
        return Obx(
          () => CustomModalWidget(
            isOverlay: false,
            onClose: close,
            title: 'Update Payment Method',
            subtitle:
                'Save or update billing credentials for ${subscription.customer} (${subscription.id}).',
            headerLeading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              alignment: Alignment.center,
              child: const Icon(LucideIcons.creditCard, size: 18),
            ),
            footer: Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 10,
              children: [
                CustomOutlinedButton(
                  text: 'Cancel',
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  onPressed: close,
                ),
                CustomPrimaryButton(
                  text: 'Save Method',
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  isLoading: controller.isSavingPaymentMethod.value,
                  onPressed: () async {
                    final saved = await controller.submitPaymentMethodUpdate(
                      subscription,
                    );
                    if (saved) close();
                  },
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment Type',
                  style: AppTypography.r12.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['CARD', 'UPI', 'NETBANKING'].map((type) {
                    final isSelected =
                        controller.selectedPaymentMethodType.value == type;
                    return ChoiceChip(
                      label: Text(type),
                      selected: isSelected,
                      onSelected: (_) =>
                          controller.selectedPaymentMethodType.value = type,
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: controller.pmLabelController,
                  label: 'Card or Account Label',
                  hintText: 'e.g. Visa ending 4242 or HDFC UPI',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: controller.pmLast4Controller,
                        label: 'Last 4 Digits (Optional)',
                        hintText: '4242',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: controller.pmExpiryController,
                        label: 'Expiry (Optional)',
                        hintText: '08/28',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
      child: events.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No activity recorded for this subscription yet.',
                style: AppTypography.r13.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            )
          : CustomTimelineWidget(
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
