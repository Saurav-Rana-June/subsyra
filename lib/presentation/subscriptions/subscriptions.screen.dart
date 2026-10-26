import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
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
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 32 : 16,
          vertical: isDesktop ? 24 : 16,
        ),
        child: _buildBody(context, isDesktop: isDesktop),
      ),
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
        onPressed: controller.onPayNow,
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
        onPressed: controller.onKeepCurrentPlan,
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
            onPressed: controller.onChangePlan,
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
            onPressed: controller.onCancelSubscription,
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
    final theme = Theme.of(context);
    return Obx(() {
      final activeFilter = controller.selectedFilter.value;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: SubscriptionsController.statusFilterTabs.map((tab) {
            final isSelected = tab == activeFilter;
            final count = controller.getTabCount(tab);

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => controller.setFilter(tab),
                borderRadius: BorderRadius.circular(AppRadius.input),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tab,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isSelected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$count',
                        style: AppTypography.r11.copyWith(
                          color: isSelected
                              ? theme.colorScheme.onPrimary.withValues(
                                  alpha: 0.8,
                                )
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.8,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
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
                  child: OutlinedButton(
                    onPressed: () => controller.onRowAction(item),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: theme.colorScheme.surface,
                      foregroundColor: theme.colorScheme.onSurface,
                      elevation: 0,
                      minimumSize: const Size(0, 36),
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      side: BorderSide(
                        color: theme.colorScheme.outline,
                        width: 1,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      textStyle: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: Text(
                      item.action,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(LucideIcons.moreVertical, size: 18),
                  color: AppColors.textSecondaryLight,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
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
    final theme = Theme.of(context);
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

          final paginationControls = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Previous Page Button
              CustomOutlinedButton(
                width: 32,
                height: 32,
                iconData: LucideIcons.chevronLeft,
                iconSize: 14,
                tooltip: 'Previous Page',
                enabled: currentPage > 1,
                onPressed: currentPage > 1 ? controller.previousPage : null,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              const SizedBox(width: 6),

              // Page Number Buttons
              for (int i = 1; i <= totalPages; i++) ...[
                if (i == currentPage)
                  CustomPrimaryButton(
                    text: '$i',
                    width: 32,
                    height: 32,
                    padding: EdgeInsets.zero,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  )
                else
                  CustomOutlinedButton(
                    text: '$i',
                    width: 32,
                    height: 32,
                    padding: EdgeInsets.zero,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    foregroundColor: theme.colorScheme.onSurface,
                    onPressed: () => controller.setPage(i),
                  ),
                const SizedBox(width: 6),
              ],

              // Next Page Button
              CustomOutlinedButton(
                width: 32,
                height: 32,
                iconData: LucideIcons.chevronRight,
                iconSize: 14,
                tooltip: 'Next Page',
                enabled: currentPage < totalPages,
                onPressed: currentPage < totalPages
                    ? controller.nextPage
                    : null,
                padding: EdgeInsets.zero,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
            ],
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
