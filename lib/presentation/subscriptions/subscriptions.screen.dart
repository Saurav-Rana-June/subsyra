import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/scenario/subsyra_scenario_kit.dart';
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
/// - Primary subscription hero card with dynamic billing period progress bar
/// - Reactive lifecycle status filter tabs with real-time counts
/// - Subscriptions data table with search, badges, and inline lifecycle actions.
///
/// Follows Clean Architecture and the screen clean code rule:
/// contains purely declarative UI broken into focused, reusable helper methods.
class SubscriptionsScreen extends GetView<SubscriptionsController> {
  const SubscriptionsScreen({super.key});

  /// Widget tests run without [GlobalController]; default allow like legacy admin UX.
  bool _canFeature(String feature) =>
      !Get.isRegistered<GlobalController>() ||
      GlobalController.to.can(feature);

  void _denyFeature(String actionLabel) {
    CustomSnackbar.showFailure(
      title: 'Not allowed for your role',
      message: 'You do not have permission to $actionLabel.',
    );
  }

  bool _canPrimaryRowAction(SubscriptionItem item) {
    switch (item.status) {
      case 'Active':
        return _canFeature(AppFeature.subscriptionsViewDetails);
      case 'Trialing':
        return _canFeature(AppFeature.subscriptionsChangePlan);
      case 'Past Due':
      case 'Pending Payment':
        return _canFeature(AppFeature.subscriptionsPayNow);
      case 'Paused':
        return _canFeature(AppFeature.subscriptionsPauseResume);
      case 'Cancelled':
        return _canFeature(AppFeature.subscriptionsReactivate);
      case 'Expired':
        return _canFeature(AppFeature.subscriptionsCreate) ||
            _canFeature(AppFeature.plansSubscribe) ||
            _canFeature(AppFeature.subscriptionsChangePlan);
      default:
        return _canFeature(AppFeature.subscriptionsViewDetails);
    }
  }

  void _onRowPrimaryAction(SubscriptionItem item) {
    if (!_canPrimaryRowAction(item)) {
      _denyFeature(item.action);
      return;
    }
    if (item.status == 'Expired' &&
        !_canFeature(AppFeature.subscriptionsCreate)) {
      if (_canFeature(AppFeature.plansSubscribe) ||
          _canFeature(AppFeature.subscriptionsChangePlan)) {
        controller.onChangePlan();
        return;
      }
    }
    controller.onRowAction(item);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;

    return SubsyraScenarioKit(
      scenarios: [
        Scenario.success(
          name: 'Subscriptions Ledger (Default)',
          group: 'Subscriptions',
          isDefault: true,
          description: 'Live subscriptions table with hero card, filter tabs, and action menus',
          metadata: const {'view': 'table'},
          builder: (context) => _buildView(context, isDesktop: isDesktop),
        ),
        Scenario(
          name: 'New Subscription Form',
          group: 'Subscriptions',
          description: 'Add Subscription form with plan, customer, and billing setup',
          metadata: const {'view': 'create_form'},
          builder: (context) => AddSubscriptionView(
            onBack: () {},
            onCreated: (_) {},
          ),
        ),
        Scenario(
          name: 'Subscription Details View',
          group: 'Subscriptions',
          description: 'Detailed inspection view with subscription lifecycle metrics and ledger',
          metadata: const {'view': 'details'},
          builder: (context) {
            final sampleItem = controller.subscriptionsList.isNotEmpty
                ? controller.subscriptionsList.first
                : const SubscriptionItem(
                    plan: 'Growth Plan',
                    id: '#SUB-1042',
                    customer: 'Acme Studio Inc.',
                    cadence: 'Monthly',
                    price: '₹ 1,768.82 / mo',
                    cycle: '24.10.2026 – 24.11.2026',
                    status: 'Active',
                    renew: '✓ On',
                    renewColor: AppColors.successText,
                    action: 'Manage',
                  );
            return SubscriptionDetailsView(
              item: sampleItem,
              onBack: () {},
            );
          },
        ),
        Scenario.loading(
          name: 'Loading Shimmer Table',
          group: 'Subscriptions',
          description: 'Skeleton table and hero card loader during API synchronization',
          metadata: const {'isLoading': true},
          builder: (context) => SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: const CustomListLoaderWidget.table(
              showHeroSkeleton: true,
              rowCount: 5,
              minTableWidth: 960.0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildView(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Obx(() {
        if (controller.isCreatingSubscription.value) {
          if (!_canFeature(AppFeature.subscriptionsCreate)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              controller.cancelCreateSubscription();
              _denyFeature('create a new subscription');
            });
          } else {
            return AddSubscriptionView(
              onBack: controller.cancelCreateSubscription,
              onCreated: controller.addSubscription,
            );
          }
        }

        final selected = controller.selectedSubscription.value;
        if (selected != null) {
          if (!_canFeature(AppFeature.subscriptionsViewDetails)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              controller.clearSelectedSubscription();
              _denyFeature('view subscription details');
            });
          } else {
            return SubscriptionDetailsView(
              item: selected,
              onBack: controller.clearSelectedSubscription,
            );
          }
        }

        if (controller.isLoading.value && !controller.hasLoadedFromApi.value) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: const CustomListLoaderWidget.table(
              showHeroSkeleton: true,
              rowCount: 5,
              minTableWidth: 960.0,
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _canFeature(AppFeature.subscriptionsView)
              ? () => controller.fetchSubscriptions()
              : () async {},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: _buildBody(context, isDesktop: isDesktop),
          ),
        );
      }),
    );
  }

  Widget _buildBody(BuildContext context, {required bool isDesktop}) {
    final pastDue = controller.pastDueSubscription;
    final downgradeSub = controller.scheduledDowngradeSubscription;
    final hero = controller.heroSubscription;
    final errorMsg = controller.errorMessage.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (controller.isProcessingAction.value) ...[
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: 12),
        ],
        if (errorMsg != null && controller.subscriptionsList.isEmpty) ...[
          _buildErrorBanner(context, errorMsg),
          const SizedBox(height: 16),
        ],
        if (pastDue != null && _canFeature(AppFeature.subscriptionsView)) ...[
          _buildDunningBanner(context, pastDue),
          const SizedBox(height: 16),
        ],
        if (downgradeSub != null && _canFeature(AppFeature.subscriptionsView)) ...[
          _buildDowngradeBanner(context, downgradeSub),
          const SizedBox(height: 16),
        ],
        if (hero != null && _canFeature(AppFeature.subscriptionsView)) ...[
          _buildHeroCard(context, hero, isDesktop: isDesktop),
          const SizedBox(height: 24),
        ],
        if (_canFeature(AppFeature.subscriptionsView)) ...[
          _buildFilterBar(context, isDesktop: isDesktop),
          const SizedBox(height: 16),
          _buildSubscriptionsTable(context, isDesktop: isDesktop),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Dynamic Alert & Error Banners
  // ---------------------------------------------------------------------------

  Widget _buildErrorBanner(BuildContext context, String message) {
    return CustomInfoBanner.danger(
      title: 'Failed to sync subscriptions',
      description: message,
      action: _canFeature(AppFeature.subscriptionsView)
          ? CustomOutlinedButton(
              text: 'Retry',
              onPressed: () => controller.fetchSubscriptions(),
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            )
          : null,
    );
  }

  /// High-priority Dunning alert banner rendered when a subscription is in PAST_DUE status.
  Widget _buildDunningBanner(BuildContext context, SubscriptionItem pastDue) {
    return CustomInfoBanner.danger(
      title: controller.activeDunningTitle,
      description: controller.activeDunningDescription,
      action: _canFeature(AppFeature.subscriptionsPayNow)
          ? CustomPrimaryButton(
        text: 'Pay Now',
        onPressed: () async {
          final confirmed = await CustomConfirmationModal.show(
            context: context,
            title: 'Proceed to Payment',
            message:
                'You will be redirected to the secure payment portal to settle the overdue invoice for ${pastDue.customer}.',
            confirmText: 'Pay Now',
            cancelText: 'Cancel',
            iconData: LucideIcons.creditCard,
          );
          if (confirmed == true) {
            controller.onPayNow(pastDue);
          }
        },
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.lightSurface,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
      )
          : null,
    );
  }

  /// Informational banner notifying subscriber of a scheduled plan downgrade.
  Widget _buildDowngradeBanner(
    BuildContext context,
    SubscriptionItem downgradeSub,
  ) {
    return CustomInfoBanner.info(
      title: SubscriptionsController.downgradeTitle,
      description: controller.activeDowngradeDescription,
      action: _canFeature(AppFeature.subscriptionsChangePlan)
          ? CustomOutlinedButton(
        text: 'Keep Current Plan',
        onPressed: () async {
          final confirmed = await CustomConfirmationModal.show(
            context: context,
            title: 'Keep Current Plan',
            message:
                'Are you sure you want to cancel the scheduled downgrade and remain on the ${downgradeSub.plan} Plan?',
            confirmText: 'Keep Plan',
            cancelText: 'Dismiss',
            iconData: LucideIcons.shieldCheck,
          );
          if (confirmed == true) {
            controller.onKeepCurrentPlan(downgradeSub);
          }
        },
        borderColor: AppColors.lightBorder,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
      )
          : null,
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Primary Active Subscription Hero Card
  // ---------------------------------------------------------------------------

  Widget _buildHeroCard(
    BuildContext context,
    SubscriptionItem hero, {
    required bool isDesktop,
  }) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroTopRow(context, isDesktop: isDesktop),
          const SizedBox(height: 24),
          _buildHeroProgress(context),
          const SizedBox(height: 20),
          _buildHeroActions(context, hero, isDesktop: isDesktop),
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
                            controller.activeHeroPlanName,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h3.copyWith(
                              fontSize: AppScale.font(22),
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildItemStatusBadge(controller.activeHeroPlanStatus),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      controller.activeHeroCadenceNotice,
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
              controller.activeHeroPrice,
              style: AppTypography.h1.copyWith(
                fontSize: AppScale.font(32),
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              controller.activeHeroPriceInterval,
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
              controller.activeHeroPeriodStats,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Progress Track
        CustomProgressBar(
          value: controller.activeHeroProgressFactor,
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
                    text: controller.activeHeroPeriodStart,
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
                    text: controller.activeHeroPeriodNext,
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

  Widget _buildHeroActions(
    BuildContext context,
    SubscriptionItem hero, {
    required bool isDesktop,
  }) {
    final theme = Theme.of(context);
    final isAlreadyCancelledOrExpired =
        hero.status == 'Cancelled' ||
        hero.status == 'Expired' ||
        hero.cancelAtPeriodEnd;

    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          if (_canFeature(AppFeature.subscriptionsChangePlan)) ...[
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
              foregroundColor: AppColors.lightSurface,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            const SizedBox(width: 12),
          ],
          if (_canFeature(AppFeature.subscriptionsViewInvoices))
            CustomOutlinedButton(
              text: 'View Invoices',
              onPressed: () => controller.onViewInvoices(hero),
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
          const Spacer(),
          if (!isAlreadyCancelledOrExpired &&
              _canFeature(AppFeature.subscriptionsCancel))
            CustomTextButton(
              text: 'Cancel Subscription',
              onPressed: () async {
                final confirmed = await CustomConfirmationModal.show(
                  context: context,
                  title: 'Cancel Subscription',
                  message:
                      'Are you sure you want to cancel your ${controller.activeHeroPlanName}? Your access will remain active until the end of your billing cycle on ${controller.activeHeroPeriodNext}.',
                  confirmText: 'Yes, Cancel',
                  cancelText: 'Keep Subscription',
                  isDestructive: true,
                  iconData: LucideIcons.alertTriangle,
                );
                if (confirmed == true) {
                  controller.onCancelSubscription(hero);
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
            CustomPaginatedTable(
              minTableWidth: 960.0,
              columns: const [
                CustomTableColumn(label: 'Subscription', flex: 15),
                CustomTableColumn(label: 'Customer', flex: 13),
                CustomTableColumn(label: 'Billing', flex: 10),
                CustomTableColumn(label: 'Current cycle', flex: 15),
                CustomTableColumn(label: 'Status', flex: 12),
                CustomTableColumn(label: 'Auto-renew', flex: 11),
                CustomTableColumn(
                  label: 'Actions',
                  flex: 16,
                  headerAlignment: TextAlign.right,
                ),
              ],
              rows: rows.map((item) => _buildTableRow(context, item)).toList(),
              currentPage: controller.currentPage.value,
              totalPages: controller.totalPages,
              emptyState: _buildEmptyState(context),
              showFooter: false,
            ),
            _buildTableFooter(context, rows.length, totalCount),
          ],
        );
      }),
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
                if (_canPrimaryRowAction(item))
                  Flexible(
                    child: CustomOutlinedButton(
                      text: item.action,
                      onPressed: () => _onRowPrimaryAction(item),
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
    final isCancelledOrPendingCancel =
        item.status == 'Cancelled' || item.cancelAtPeriodEnd;

    final generalItems = <CustomMoreActionItem<String>>[];
    if (_canFeature(AppFeature.subscriptionsViewDetails)) {
      generalItems.add(
        const CustomMoreActionItem(
          value: 'details',
          iconData: LucideIcons.fileText,
          label: 'View Details',
        ),
      );
    }
    if (_canFeature(AppFeature.subscriptionsViewInvoices)) {
      generalItems.add(
        const CustomMoreActionItem(
          value: 'invoices',
          iconData: LucideIcons.receipt,
          label: 'View Invoices',
        ),
      );
    }
    if (_canFeature(AppFeature.subscriptionsUpdatePaymentMethod)) {
      generalItems.add(
        const CustomMoreActionItem(
          value: 'payment_method',
          iconData: LucideIcons.creditCard,
          label: 'Update Payment Method',
        ),
      );
    }
    if (_canFeature(AppFeature.subscriptionsIssueRefund)) {
      generalItems.add(
        const CustomMoreActionItem(
          value: 'refund',
          iconData: LucideIcons.rotateCcw,
          label: 'Issue Refund',
        ),
      );
    }

    final lifecycleItems = <CustomMoreActionItem<String>>[];
    if ((item.status == 'Active' ||
            item.status == 'Trialing' ||
            isPaused) &&
        _canFeature(AppFeature.subscriptionsPauseResume)) {
      lifecycleItems.add(
        CustomMoreActionItem(
          value: 'pause_resume',
          iconData: isPaused
              ? LucideIcons.playCircle
              : LucideIcons.pauseCircle,
          label: isPaused ? 'Resume Subscription' : 'Pause Subscription',
        ),
      );
    }
    if (isCancelledOrPendingCancel &&
        _canFeature(AppFeature.subscriptionsReactivate)) {
      lifecycleItems.add(
        const CustomMoreActionItem(
          value: 'reactivate',
          iconData: LucideIcons.refreshCw,
          label: 'Reactivate Subscription',
        ),
      );
    } else if (!isCancelledOrPendingCancel &&
        _canFeature(AppFeature.subscriptionsCancel)) {
      lifecycleItems.add(
        const CustomMoreActionItem(
          value: 'cancel',
          iconData: LucideIcons.trash2,
          label: 'Cancel Subscription',
          isDestructive: true,
        ),
      );
    }

    final items = <CustomMoreActionItem<String>>[...generalItems];
    if (lifecycleItems.isNotEmpty) {
      if (generalItems.isNotEmpty) {
        items.add(const CustomMoreActionItem.divider());
      }
      items.addAll(lifecycleItems);
    }

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return CustomMoreActionButton<String>(
      onSelected: (action) => _handleRowMenuAction(context, action, item),
      items: items,
    );
  }

  Future<void> _handleRowMenuAction(
    BuildContext context,
    String action,
    SubscriptionItem item,
  ) async {
    switch (action) {
      case 'details':
        if (!_canFeature(AppFeature.subscriptionsViewDetails)) {
          _denyFeature('view subscription details');
          return;
        }
        controller.onViewDetails(item);
        break;
      case 'invoices':
        if (!_canFeature(AppFeature.subscriptionsViewInvoices)) {
          _denyFeature('view invoices');
          return;
        }
        controller.onViewInvoicesForItem(item);
        break;
      case 'payment_method':
        if (!_canFeature(AppFeature.subscriptionsUpdatePaymentMethod)) {
          _denyFeature('update the payment method');
          return;
        }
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
        if (!_canFeature(AppFeature.subscriptionsIssueRefund)) {
          _denyFeature('issue a refund');
          return;
        }
        await controller.openIssueRefundFlow(context, item);
        break;
      case 'pause_resume':
        if (!_canFeature(AppFeature.subscriptionsPauseResume)) {
          _denyFeature('pause or resume this subscription');
          return;
        }
        final isPausing = item.status != 'Paused';
        final confirmed = await CustomConfirmationModal.show(
          context: context,
          title: isPausing ? 'Pause Subscription' : 'Resume Subscription',
          message: isPausing
              ? 'Are you sure you want to pause recurring billing for ${item.customer} (${item.id})? Automatic renewals will be suspended.'
              : 'Resume recurring billing and automated renewals for ${item.customer} (${item.id})?',
          confirmText: isPausing ? 'Pause Subscription' : 'Resume Subscription',
          cancelText: 'Cancel',
          iconData: isPausing
              ? LucideIcons.pauseCircle
              : LucideIcons.playCircle,
        );
        if (confirmed == true) {
          controller.onTogglePauseSubscription(item);
        }
        break;
      case 'reactivate':
        if (!_canFeature(AppFeature.subscriptionsReactivate)) {
          _denyFeature('reactivate this subscription');
          return;
        }
        final confirmed = await CustomConfirmationModal.show(
          context: context,
          title: 'Reactivate Subscription',
          message:
              'Restore auto-renewal for ${item.customer} (${item.id}) on the ${item.plan} plan?',
          confirmText: 'Reactivate',
          cancelText: 'Cancel',
          iconData: LucideIcons.refreshCw,
        );
        if (confirmed == true) {
          controller.onReactivateSubscription(item);
        }
        break;
      case 'cancel':
        if (!_canFeature(AppFeature.subscriptionsCancel)) {
          _denyFeature('cancel this subscription');
          return;
        }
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
  }

  Widget _buildItemStatusBadge(String status) {
    switch (status) {
      case 'Active':
        return const CustomStatusBadge.success(label: 'Active');
      case 'Trialing':
        return const CustomStatusBadge.info(label: 'Trialing');
      case 'Past Due':
        return const CustomStatusBadge.danger(label: 'Past Due');
      case 'Paused':
      case 'Pending Payment':
        return CustomStatusBadge.warning(label: status);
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
          textColor: AppColors.lightSurface,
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

          final countText = Text(
            total == 0
                ? 'No subscriptions'
                : 'Showing $start–$end of $total subscriptions',
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                countText,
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
            children: [countText, paginationControls],
          );
        },
      ),
    );
  }
}
