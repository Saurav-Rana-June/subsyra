import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/subscriptions/views/add_subscription.view.dart';
import 'package:subsyra/presentation/subscriptions/views/subscription_details.view.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subsyra Subscriptions Management Screen.
///
/// Implements the subscription lifecycle specifications:
/// - Prominent past-due dunning grace period alert banner
/// - Scheduled plan downgrade notice banner
/// - Primary subscription hero card with billing period progress bar
/// - Reactive lifecycle status filter tabs with real-time counts
/// - Subscriptions data table with search, badges, and inline actions.
///
/// Follows Clean Architecture and the screen clean code rule:
/// contains purely declarative UI broken into focused, reusable helper methods.
class SubscriptionsScreen extends GetView<SubscriptionsController> {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Obx(() {
        if (controller.isCreatingSubscription.value) {
          return AddSubscriptionView(
            onBack: controller.cancelCreateSubscription,
            onCreated: controller.addSubscription,
          );
        }

        final selected = controller.selectedSubscription.value;
        if (selected != null) {
          return SubscriptionDetailsView(
            item: selected,
            onBack: controller.clearSelectedSubscription,
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 32 : 16,
            vertical: isDesktop ? 24 : 16,
          ),
          child: _buildBody(context, isDesktop: isDesktop),
        );
      }),
    );
  }

  Widget _buildBody(BuildContext context, {required bool isDesktop}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDunningBanner(context),
        const SizedBox(height: 16),
        _buildDowngradeBanner(context),
        const SizedBox(height: 16),
        _buildHeroCard(context, isDesktop: isDesktop),
        const SizedBox(height: 24),
        _buildFilterBar(context, isDesktop: isDesktop),
        const SizedBox(height: 16),
        _buildSubscriptionsTable(context, isDesktop: isDesktop),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Dynamic Alert Banners
  // ---------------------------------------------------------------------------

  /// High-priority Dunning alert banner rendered when an account is in PAST_DUE status.
  Widget _buildDunningBanner(BuildContext context) {
    return CustomInfoBanner.danger(
      title: SubscriptionsController.dunningTitle,
      description: SubscriptionsController.dunningDescription,
      action: CustomPrimaryButton(
        text: 'Pay Now',
        onPressed: () async {
          final confirmed = await CustomConfirmationModal.show(
            context: context,
            title: 'Proceed to Payment',
            message:
                'You will be redirected to the secure payment portal to settle the overdue invoice for Orbit Health.',
            confirmText: 'Pay Now',
            cancelText: 'Cancel',
            iconData: LucideIcons.creditCard,
          );
          if (confirmed == true) {
            controller.onPayNow();
          }
        },
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    );
  }

  /// Informational banner notifying subscriber of a scheduled plan downgrade.
  Widget _buildDowngradeBanner(BuildContext context) {
    return CustomInfoBanner.info(
      title: SubscriptionsController.downgradeTitle,
      description: SubscriptionsController.downgradeDescription,
      action: CustomOutlinedButton(
        text: 'Keep Current Plan',
        onPressed: () async {
          final confirmed = await CustomConfirmationModal.show(
            context: context,
            title: 'Keep Current Plan',
            message:
                'Are you sure you want to cancel the scheduled downgrade and remain on the Enterprise Plan?',
            confirmText: 'Keep Plan',
            cancelText: 'Dismiss',
            iconData: LucideIcons.shieldCheck,
          );
          if (confirmed == true) {
            controller.onKeepCurrentPlan();
          }
        },
        borderColor: const Color(0xFFC9D8F5),
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Primary Active Subscription Hero Card
  // ---------------------------------------------------------------------------

  Widget _buildHeroCard(BuildContext context, {required bool isDesktop}) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroTopRow(context, isDesktop: isDesktop),
          const SizedBox(height: 24),
          _buildHeroProgress(context),
          const SizedBox(height: 20),
          _buildHeroActions(context, isDesktop: isDesktop),
        ],
      ),
    );
  }

  Widget _buildHeroTopRow(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Left: Plan icon and details
        Expanded(
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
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
                            SubscriptionsController.heroPlanName,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h3.copyWith(
                              fontSize: AppScale.font(22),
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const CustomStatusBadge.success(
                          label: SubscriptionsController.heroPlanStatus,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      SubscriptionsController.heroCadenceNotice,
                      overflow: TextOverflow.ellipsis,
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

        // Right: Pricing callout
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              SubscriptionsController.heroPriceFormatted,
              style: AppTypography.h1.copyWith(
                fontSize: AppScale.font(32),
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              SubscriptionsController.heroPriceInterval,
              style: AppTypography.r14.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroProgress(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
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
              SubscriptionsController.heroPeriodStats,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Progress Track
        const CustomProgressBar(
          value: SubscriptionsController.heroProgressFactor,
          height: 10,
        ),
        const SizedBox(height: 10),

        // Started and Next Renewal dates
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text.rich(
              TextSpan(
                text: 'Started ',
                style: AppTypography.r13.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
                children: [
                  TextSpan(
                    text: SubscriptionsController.heroPeriodStart,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Text.rich(
              TextSpan(
                text: 'Next renewal ',
                style: AppTypography.r13.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
                children: [
                  TextSpan(
                    text: SubscriptionsController.heroPeriodNext,
                    style: TextStyle(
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
    );
  }

  Widget _buildHeroActions(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          CustomPrimaryButton(
            text: 'Change Plan',
            onPressed: () async {
              final confirmed = await CustomConfirmationModal.show(
                context: context,
                title: 'Change Subscription Plan',
                message:
                    'Are you sure you want to change your current plan? You will be able to review prorated pricing before finalizing.',
                confirmText: 'Continue',
                cancelText: 'Cancel',
                iconData: LucideIcons.layers,
              );
              if (confirmed == true) {
                controller.onChangePlan();
              }
            },
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          const SizedBox(width: 12),
          CustomOutlinedButton(
            text: 'View Invoices',
            onPressed: controller.onViewInvoices,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),

          const Spacer(),
          CustomTextButton(
            text: 'Cancel Subscription',
            onPressed: () async {
              final confirmed = await CustomConfirmationModal.show(
                context: context,
                title: 'Cancel Subscription',
                message:
                    'Are you sure you want to cancel your Enterprise Plan? Your access will remain active until the end of your billing cycle on 10.11.2026.',
                confirmText: 'Yes, Cancel',
                cancelText: 'Keep Subscription',
                isDestructive: true,
                iconData: LucideIcons.alertTriangle,
              );
              if (confirmed == true) {
                controller.onCancelSubscription();
              }
            },
            foregroundColor: AppColors.dangerText,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            underline: true,
            fontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Filter Bar (Status Tabs & Search Input)
  // ---------------------------------------------------------------------------

  Widget _buildFilterBar(BuildContext context, {required bool isDesktop}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: _buildStatusTabs(context)),
        const SizedBox(width: 16),
        _buildSearchField(context),
      ],
    );
  }

  Widget _buildStatusTabs(BuildContext context) {
    return Obx(() {
      return CustomFilterTabs.fromStrings(
        tabs: SubscriptionsController.statusFilterTabs,
        selectedTab: controller.selectedFilter.value,
        onTabSelected: controller.setFilter,
        countBuilder: controller.getTabCount,
      );
    });
  }

  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 280,
      child: CustomTextField(
        controller: controller.searchController,
        hintText: 'Search plan, customer or ID',
        hintStyle: AppTypography.r13.copyWith(color: AppColors.textHintLight),
        style: AppTypography.r13.copyWith(color: theme.colorScheme.onSurface),
        fillColor: AppColors.lightInputBackground,
        borderRadius: BorderRadius.circular(AppRadius.input),
        prefixIconData: LucideIcons.search,
        prefixIconSize: 16,
        prefixIconColor: AppColors.textSecondaryLight,
        prefixIconConstraints: const BoxConstraints(
          minWidth: 40,
          minHeight: 44,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Subscriptions Data Table
  // ---------------------------------------------------------------------------

  Widget _buildSubscriptionsTable(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Obx(() {
        final rows = controller.paginatedSubscriptions;
        final totalCount = controller.filteredSubscriptions.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                const minTableWidth = 960.0;
                final tableWidth = constraints.maxWidth > minTableWidth
                    ? constraints.maxWidth
                    : minTableWidth;

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: tableWidth,
                    child: Column(
                      children: [
                        _buildTableHeader(context),
                        if (rows.isEmpty)
                          _buildEmptyState(context)
                        else
                          ...rows.map((item) => _buildTableRow(context, item)),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildTableFooter(context, rows.length, totalCount),
          ],
        );
      }),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 15,
            child: Text(
              'Subscription',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 13,
            child: Text(
              'Customer',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(
              'Billing',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 15,
            child: Text(
              'Current cycle',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(
              'Status',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 11,
            child: Text(
              'Auto-renew',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            flex: 16,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  'Actions',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, SubscriptionItem item) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant,
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          // Subscription (Plan + ID)
          Expanded(
            flex: 15,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.plan,
                  style: AppTypography.r13.copyWith(
                    fontWeight: FontWeight.w500,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  item.id,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),

          // Customer
          Expanded(
            flex: 13,
            child: Text(
              item.customer,
              style: AppTypography.r13.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),

          // Billing (Cadence + Price)
          Expanded(
            flex: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.cadence,
                  style: AppTypography.r13.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  item.price,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),

          // Current Cycle
          Expanded(
            flex: 15,
            child: Text(
              item.cycle,
              style: AppTypography.r12.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),

          // Status Badge
          Expanded(
            flex: 12,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _buildItemStatusBadge(item.status),
            ),
          ),

          // Auto-renew
          Expanded(
            flex: 11,
            child: Text(
              item.renew,
              style: AppTypography.r12.copyWith(
                color: item.renewColor,
                fontWeight: item.renew == '✓ On'
                    ? FontWeight.w500
                    : FontWeight.w400,
              ),
            ),
          ),

          // Inline Actions + 3-dots popup
          Expanded(
            flex: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: CustomOutlinedButton(
                    text: item.action,
                    onPressed: () => controller.onRowAction(item),
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 4),
                _buildRowActionsMenu(context, item),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRowActionsMenu(BuildContext context, SubscriptionItem item) {
    final isPaused = item.status == 'Paused';

    return CustomMoreActionButton<String>(
      onSelected: (action) async {
        switch (action) {
          case 'details':
            controller.onViewDetails(item);
            break;
          case 'invoices':
            controller.onViewInvoicesForItem(item);
            break;
          case 'payment_method':
            final confirmed = await CustomConfirmationModal.show(
              context: context,
              title: 'Update Payment Method',
              message:
                  'Update the default credit card or payment credentials for ${item.customer} (${item.id})?',
              confirmText: 'Proceed to Update',
              cancelText: 'Cancel',
              iconData: LucideIcons.creditCard,
            );
            if (confirmed == true) {
              controller.onUpdatePaymentMethod(item);
            }
            break;
          case 'refund':
            final parsedAmount = double.tryParse(
                  item.price.replaceAll(RegExp(r'[^0-9.]'), ''),
                ) ??
                4999.00;
            final result = await IssueRefundModalWidget.show(
              context: context,
              paymentId: 'pay_${item.id.toLowerCase()}',
              paymentMethod: 'Credit Card (ending 4242)',
              amount: parsedAmount,
            );
            if (result != null) {
              controller.onIssueRefundForItem(
                item,
                amount: result.amount,
                isFull: result.isFull,
                reason: result.reason,
              );
            }
            break;
          case 'pause_resume':
            final isPausing = item.status != 'Paused';
            final confirmed = await CustomConfirmationModal.show(
              context: context,
              title: isPausing ? 'Pause Subscription' : 'Resume Subscription',
              message: isPausing
                  ? 'Are you sure you want to pause recurring billing for ${item.customer} (${item.id})? Automatic renewals will be suspended.'
                  : 'Resume recurring billing and automated renewals for ${item.customer} (${item.id})?',
              confirmText: isPausing
                  ? 'Pause Subscription'
                  : 'Resume Subscription',
              cancelText: 'Cancel',
              iconData: isPausing
                  ? LucideIcons.pauseCircle
                  : LucideIcons.playCircle,
            );
            if (confirmed == true) {
              controller.onTogglePauseSubscription(item);
            }
            break;
          case 'cancel':
            final confirmed = await CustomConfirmationModal.show(
              context: context,
              title: 'Cancel Subscription',
              message:
                  'Are you sure you want to cancel the ${item.plan} plan for ${item.customer} (${item.id})? Access will remain active until the period ends.',
              confirmText: 'Yes, Cancel',
              cancelText: 'Keep Subscription',
              isDestructive: true,
              iconData: LucideIcons.trash2,
            );
            if (confirmed == true) {
              controller.onCancelSubscriptionForItem(item);
            }
            break;
        }
      },
      items: [
        const CustomMoreActionItem(
          value: 'details',
          iconData: LucideIcons.fileText,
          label: 'View Details',
        ),
        const CustomMoreActionItem(
          value: 'invoices',
          iconData: LucideIcons.receipt,
          label: 'View Invoices',
        ),
        const CustomMoreActionItem(
          value: 'payment_method',
          iconData: LucideIcons.creditCard,
          label: 'Update Payment Method',
        ),
        const CustomMoreActionItem(
          value: 'refund',
          iconData: LucideIcons.rotateCcw,
          label: 'Issue Refund',
        ),
        const CustomMoreActionItem.divider(),
        CustomMoreActionItem(
          value: 'pause_resume',
          iconData: isPaused ? LucideIcons.playCircle : LucideIcons.pauseCircle,
          label: isPaused ? 'Resume Subscription' : 'Pause Subscription',
        ),
        const CustomMoreActionItem(
          value: 'cancel',
          iconData: LucideIcons.trash2,
          label: 'Cancel Subscription',
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildItemStatusBadge(String status) {
    switch (status) {
      case 'Active':
        return const CustomStatusBadge.success(label: 'Active');
      case 'Trialing':
        return const CustomStatusBadge.info(label: 'Trialing');
      case 'Past Due':
        return const CustomStatusBadge.danger(label: 'Past Due');
      case 'Pending Payment':
        return const CustomStatusBadge.warning(label: 'Pending Payment');
      case 'Cancelled':
        return const CustomStatusBadge(
          label: 'Cancelled',
          backgroundColor: AppColors.lightInputBackground,
          textColor: AppColors.textSecondaryLight,
        );
      case 'Expired':
        return const CustomStatusBadge(
          label: 'Expired',
          backgroundColor: AppColors.primaryCharcoal,
          textColor: Colors.white,
        );
      default:
        return CustomStatusBadge.fromStatus(status);
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      alignment: Alignment.center,
      child: Text(
        'No subscriptions match your filters.',
        style: AppTypography.r13.copyWith(color: AppColors.textSecondaryLight),
      ),
    );
  }

  Widget _buildTableFooter(BuildContext context, int shown, int total) {
    final currentPage = controller.currentPage.value;
    final totalPages = controller.totalPages;
    final rowsPerPage = controller.rowsPerPage.value;

    final start = total == 0 ? 0 : (currentPage - 1) * rowsPerPage + 1;
    final end = (currentPage * rowsPerPage).clamp(0, total);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 600;

          final paginationControls = CustomPaginatedNavigationWidget(
            currentPage: currentPage,
            totalPages: totalPages,
            onPageChanged: controller.setPage,
            onPreviousPage: currentPage > 1 ? controller.previousPage : null,
            onNextPage: currentPage < totalPages ? controller.nextPage : null,
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  total == 0
                      ? 'No subscriptions'
                      : 'Showing $start–$end of $total subscriptions',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: paginationControls,
                ),
              ],
            );
          }

          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                total == 0
                    ? 'No subscriptions'
                    : 'Showing $start–$end of $total subscriptions',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              paginationControls,
            ],
          );
        },
      ),
    );
  }
}
