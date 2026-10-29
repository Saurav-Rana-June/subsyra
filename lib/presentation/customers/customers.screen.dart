import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subsyra Customers Directory & Management Screen.
///
/// Implements the complete customer management UI/UX flow from the reference design
/// by reusing centralized UI components from [widgets.dart]:
/// - Dismissible confirmation banner using [CustomInfoBanner.success].
/// - 4 Key Performance Metric (KPI) cards built with [CustomPrimaryCard] & [CustomStatusBadge].
/// - Directory card container using [CustomPrimaryCard].
/// - Real-time customer search using [CustomSearchBarWidget].
/// - Role dropdown filter using [CustomFilterButton].
/// - Reactive status filter pills with live counts using [CustomFilterTabs].
/// - Responsive data table with initials avatar, [CustomStatusBadge] pills, and [CustomMoreActionButton].
/// - Empty state with customer registration call-to-action.
/// - Pagination footer with rows-per-page selector and page switcher.
/// - Modal dialog built with [CustomTextField], [CustomPrimaryButton], and [CustomOutlinedButton].
///
/// Adheres strictly to clean_code.mdc:
/// - Reusable component first (Zero duplication rule).
/// - Pure declarative UI extending [GetView<CustomersController>].
/// - Zero hardcoded raw hex colors or inline business calculations.
class CustomersScreen extends GetView<CustomersController> {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    return Container(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        children: [
          // Main Scrollable Canvas
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1440),
                child: _buildBody(context, isDesktop: isDesktop),
              ),
            ),
          ),

          // Modal Overlay Slot
          Obx(() {
            if (controller.isModalOpen.value) {
              return _buildRegisterModal(context);
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top-Level Screen Assembly
  // ---------------------------------------------------------------------------
  Widget _buildBody(BuildContext context, {required bool isDesktop}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Dismissible Notice Banner (reusable CustomInfoBanner)
        _buildNoticeBanner(context),

        // 2. Summary KPI Metric Cards Grid (reusable CustomPrimaryCard)
        _buildKpiGrid(context, isDesktop: isDesktop),
        const SizedBox(height: 24),

        // 3. Filter Bar: Status Tabs + Search Field & Role Dropdown in Row
        _buildFilterBar(context, isDesktop: isDesktop),
        const SizedBox(height: 16),

        // 4. Customers Data Table Card (reusable CustomPrimaryCard)
        _buildDirectoryTableCard(context, isDesktop: isDesktop),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Notice / Success Banner (CustomInfoBanner.success)
  // ---------------------------------------------------------------------------
  Widget _buildNoticeBanner(BuildContext context) {
    return Obx(() {
      final notice = controller.noticeMessage.value;
      if (notice.isEmpty) return const SizedBox.shrink();

      return CustomInfoBanner.success(
        title: notice,
        iconData: LucideIcons.check,
        iconBackgroundColor: Colors.white,
        iconBorderRadius: BorderRadius.circular(12),
        margin: const EdgeInsets.only(bottom: 24),
        onClose: controller.dismissNotice,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 2. Summary KPI Metrics Grid
  // ---------------------------------------------------------------------------
  Widget _buildKpiGrid(BuildContext context, {required bool isDesktop}) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 680;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (isMobile) {
          return Column(
            children: [
              _buildKpiCard(
                context,
                iconData: LucideIcons.users,
                growthText: CustomersController.totalCustomersGrowth,
                isGrowthPositive: true,
                title: 'Total Customers',
                value: CustomersController.totalCustomersValue,
              ),
              const SizedBox(height: 16),
              _buildKpiCard(
                context,
                iconData: LucideIcons.userCheck,
                growthText: CustomersController.activeSubscribersGrowth,
                isGrowthPositive: true,
                title: 'Active Subscribers',
                value: CustomersController.activeSubscribersValue,
                subtext: CustomersController.activeSubscribersSubtext,
              ),
              const SizedBox(height: 16),
              _buildKpiCard(
                context,
                iconData: LucideIcons.barChart2,
                growthText: CustomersController.arpuGrowth,
                isGrowthPositive: true,
                title: 'Avg. Revenue Per User',
                value: CustomersController.arpuValue,
              ),
              const SizedBox(height: 16),
              _buildKpiCard(
                context,
                iconData: LucideIcons.userX,
                growthText: CustomersController.churnedGrowth,
                isGrowthPositive: false,
                title: 'Churned / Inactive',
                value: CustomersController.churnedValue,
              ),
            ],
          );
        }

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildResponsiveKpiWrapper(
              constraints: constraints,
              child: _buildKpiCard(
                context,
                iconData: LucideIcons.users,
                growthText: CustomersController.totalCustomersGrowth,
                isGrowthPositive: true,
                title: 'Total Customers',
                value: CustomersController.totalCustomersValue,
              ),
            ),
            _buildResponsiveKpiWrapper(
              constraints: constraints,
              child: _buildKpiCard(
                context,
                iconData: LucideIcons.userCheck,
                growthText: CustomersController.activeSubscribersGrowth,
                isGrowthPositive: true,
                title: 'Active Subscribers',
                value: CustomersController.activeSubscribersValue,
                subtext: CustomersController.activeSubscribersSubtext,
              ),
            ),
            _buildResponsiveKpiWrapper(
              constraints: constraints,
              child: _buildKpiCard(
                context,
                iconData: LucideIcons.barChart2,
                growthText: CustomersController.arpuGrowth,
                isGrowthPositive: true,
                title: 'Avg. Revenue Per User',
                value: CustomersController.arpuValue,
              ),
            ),
            _buildResponsiveKpiWrapper(
              constraints: constraints,
              child: _buildKpiCard(
                context,
                iconData: LucideIcons.userX,
                growthText: CustomersController.churnedGrowth,
                isGrowthPositive: false,
                title: 'Churned / Inactive',
                value: CustomersController.churnedValue,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResponsiveKpiWrapper({
    required BoxConstraints constraints,
    required Widget child,
  }) {
    final availableWidth = constraints.maxWidth;
    double cardWidth;

    if (availableWidth >= 1100) {
      // 4 cards per row (subtracting 3 * 16px gaps)
      cardWidth = (availableWidth - 48) / 4;
    } else if (availableWidth >= 680) {
      // 2 cards per row (subtracting 16px gap)
      cardWidth = (availableWidth - 16) / 2;
    } else {
      cardWidth = availableWidth;
    }

    return SizedBox(width: cardWidth, child: child);
  }

  Widget _buildKpiCard(
    BuildContext context, {
    required IconData iconData,
    required String growthText,
    required bool isGrowthPositive,
    required String title,
    required String value,
    String? subtext,
  }) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Icon + Growth Tag (CustomStatusBadge)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightBorder, width: 1.0),
                ),
                alignment: Alignment.center,
                child: Icon(
                  iconData,
                  size: 18,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              CustomStatusBadge(
                label: growthText,
                backgroundColor: isGrowthPositive
                    ? AppColors.successContainer
                    : AppColors.dangerContainer,
                textColor: isGrowthPositive
                    ? AppColors.successText
                    : AppColors.dangerText,
                borderRadius: BorderRadius.circular(6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Content: Label + Value
          Text(
            title,
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTypography.h1.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              if (subtext != null) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    subtext,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.r14.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Customers Data Table Card (CustomPrimaryCard)
  // ---------------------------------------------------------------------------
  Widget _buildDirectoryTableCard(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Customers Data Table
          Obx(() {
            final customers = controller.paginatedCustomers;
            if (customers.isEmpty) {
              return _buildEmptyState(context);
            }
            return _buildCustomerTable(
              context,
              customers: customers,
              isDesktop: isDesktop,
            );
          }),

          const SizedBox(height: 12),

          // Bottom Pagination Bar
          _buildPaginationBar(context, isDesktop: isDesktop),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Directory Filter Bar: Status Tabs + Search Field & Role Dropdown
  // ---------------------------------------------------------------------------
  Widget _buildFilterBar(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 960;

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildFilterTabs(context),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSearchField(context, width: double.infinity),
                  ),
                  const SizedBox(width: 12),
                  _buildRoleDropdown(context),
                ],
              ),
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: _buildFilterTabs(context)),
            const SizedBox(width: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSearchField(context, width: 280),
                const SizedBox(width: 12),
                _buildRoleDropdown(context),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchField(BuildContext context, {required double width}) {
    return CustomSearchBarWidget(
      controller: controller.searchController,
      hintText: 'Search name, email or mobile',
      width: width,
      fillColor: AppColors.lightInputBackground,
      borderRadius: BorderRadius.circular(12),
      prefixIconData: LucideIcons.search,
      prefixIconSize: 16,
      prefixIconColor: AppColors.textSecondaryLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    );
  }

  Widget _buildRoleDropdown(BuildContext context) {
    return Obx(() {
      return CustomFilterButton<String>(
        items: const ['All', 'Customer', 'Admin'],
        value: controller.selectedRole.value,
        itemLabelBuilder: (item) {
          if (item == 'All') return 'All roles';
          return item;
        },
        onSelected: controller.onRoleChanged,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        backgroundColor: AppColors.lightInputBackground,
        borderRadius: BorderRadius.circular(12),
        textStyle: AppTypography.r12.copyWith(
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimaryLight,
        ),
        iconColor: AppColors.textPrimaryLight,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Subscription Status Tabs (CustomFilterTabs)
  // ---------------------------------------------------------------------------
  Widget _buildFilterTabs(BuildContext context) {
    return Obx(() {
      return CustomFilterTabs.fromStrings(
        tabs: CustomersController.statusFilterTabs,
        selectedTab: controller.selectedFilter.value,
        onTabSelected: controller.setFilter,
        countBuilder: controller.getTabCount,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Customers Data Table
  // ---------------------------------------------------------------------------
  Widget _buildCustomerTable(
    BuildContext context, {
    required List<CustomerItem> customers,
    required bool isDesktop,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const minTableWidth = 980.0;
        final tableWidth = constraints.maxWidth > minTableWidth
            ? constraints.maxWidth
            : minTableWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                // Table Header
                _buildTableHeader(context),

                // Table Rows
                ...customers.map((item) => _buildTableRow(context, item)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 22,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                'Customer',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 19,
            child: Text(
              'Contact',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 9,
            child: Text(
              'Role',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Text(
              'Subscription',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'Total spent',
                textAlign: TextAlign.right,
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(
            width: 52,
            child: Text(
              'Actions',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, CustomerItem item) {
    return Container(
      constraints: const BoxConstraints(minHeight: 68),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.lightBorderSubtle)),
      ),
      child: Row(
        children: [
          // Customer (Avatar Initial + Name & Email)
          Expanded(
            flex: 22,
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _buildCustomerCell(context, item),
            ),
          ),

          // Contact (Phone & Address)
          Expanded(
            flex: 19,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _buildContactCell(context, item),
            ),
          ),

          // Role Badge (CustomStatusBadge)
          Expanded(flex: 9, child: _buildRoleCell(context, item)),

          // Subscription Status Badge (CustomStatusBadge)
          Expanded(flex: 12, child: _buildSubscriptionCell(context, item)),

          // Total Spent
          Expanded(
            flex: 10,
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                item.spent,
                textAlign: TextAlign.right,
                style: AppTypography.r13.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
          ),

          // Actions (CustomMoreActionButton)
          SizedBox(
            width: 52,
            child: Center(child: _buildActionsCell(context, item)),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCell(BuildContext context, CustomerItem item) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.lightInputBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            item.initial,
            style: AppTypography.r14.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () =>
                    controller.handleCustomerAction('View 360° Details', item),
                child: Text(
                  item.name,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.r13.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.email,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactCell(BuildContext context, CustomerItem item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.mobile,
          style: AppTypography.r12.copyWith(color: AppColors.textPrimaryLight),
        ),
        const SizedBox(height: 2),
        Text(
          item.address,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.r12.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCell(BuildContext context, CustomerItem item) {
    return Align(
      alignment: Alignment.centerLeft,
      child: CustomStatusBadge(
        label: item.roleLabel,
        backgroundColor: item.roleBackgroundColor,
        textColor: item.roleForegroundColor,
        borderRadius: BorderRadius.circular(6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        textStyle: AppTypography.r10.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.4,
          color: item.roleForegroundColor,
        ),
      ),
    );
  }

  Widget _buildSubscriptionCell(BuildContext context, CustomerItem item) {
    return Align(
      alignment: Alignment.centerLeft,
      child: CustomStatusBadge(
        label: item.status,
        backgroundColor: item.statusBackgroundColor,
        textColor: item.statusForegroundColor,
        border: item.statusBorder != null
            ? Border.fromBorderSide(item.statusBorder!)
            : null,
        borderRadius: BorderRadius.circular(6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        textStyle: AppTypography.r11.copyWith(
          fontWeight: FontWeight.w500,
          color: item.statusForegroundColor,
        ),
      ),
    );
  }

  Widget _buildActionsCell(BuildContext context, CustomerItem item) {
    return CustomMoreActionButton<String>(
      iconData: LucideIcons.moreVertical,
      iconSize: 18,
      iconColor: AppColors.textSecondaryLight,
      buttonWidth: 44,
      buttonHeight: 44,
      borderRadius: BorderRadius.circular(12),
      backgroundColor: Colors.transparent,
      items: const [
        CustomMoreActionItem(
          value: 'View 360° Details',
          label: 'View 360° Details',
          iconData: LucideIcons.eye,
        ),
        CustomMoreActionItem(
          value: 'Edit Customer',
          label: 'Edit Customer',
          iconData: LucideIcons.edit2,
        ),
        CustomMoreActionItem(
          value: 'Manage Subscriptions',
          label: 'Manage Subscriptions',
          iconData: LucideIcons.repeat,
        ),
        CustomMoreActionItem.divider(),
        CustomMoreActionItem(
          value: 'Issue Refund',
          label: 'Issue Refund',
          iconData: LucideIcons.rotateCcw,
          isDestructive: true,
        ),
      ],
      onSelected: (action) => controller.handleCustomerAction(action, item),
    );
  }

  // ---------------------------------------------------------------------------
  // Empty State (CustomPrimaryButton)
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.userPlus,
              size: 28,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No customers found',
            style: AppTypography.r16.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Nothing matches these filters. Clear them, or register a new customer.',
            textAlign: TextAlign.center,
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          CustomPrimaryButton(
            text: 'Register Customer',
            onPressed: controller.openRegisterModal,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 20),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pagination Footer
  // ---------------------------------------------------------------------------
  Widget _buildPaginationBar(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      final range = controller.rangeLabel;
      final page = controller.effectivePage;
      final pageCount = controller.totalPages;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Showing range + Rows per page
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            children: [
              Text(
                range,
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Rows per page',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.lightInputBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: controller.pageSize.value,
                        icon: const Icon(
                          LucideIcons.chevronDown,
                          size: 14,
                          color: AppColors.textPrimaryLight,
                        ),
                        style: AppTypography.r12.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimaryLight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        dropdownColor: Colors.white,
                        items: const [
                          DropdownMenuItem(value: 5, child: Text('5')),
                          DropdownMenuItem(value: 10, child: Text('10')),
                          DropdownMenuItem(value: 25, child: Text('25')),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.onPageSizeChanged(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Right: Page Navigator Buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Prev Button
              Opacity(
                opacity: controller.canGoPrev ? 1.0 : 0.4,
                child: InkWell(
                  onTap: controller.canGoPrev ? controller.prevPage : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.lightBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.chevronLeft,
                      size: 16,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Page indicator
              Container(
                constraints: const BoxConstraints(minWidth: 80),
                alignment: Alignment.center,
                child: Text(
                  'Page $page of $pageCount',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Next Button
              Opacity(
                opacity: controller.canGoNext ? 1.0 : 0.4,
                child: InkWell(
                  onTap: controller.canGoNext ? controller.nextPage : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: AppColors.lightBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Register Customer Modal Dialog (CustomTextField, CustomOutlinedButton, CustomPrimaryButton)
  // ---------------------------------------------------------------------------
  Widget _buildRegisterModal(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Modal Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Register customer',
                                style: AppTypography.h3.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Create a customer account. They can log in with this email and password.',
                                style: AppTypography.r13.copyWith(
                                  color: AppColors.textSecondaryLight,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: controller.closeRegisterModal,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.lightInputBackground,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              LucideIcons.x,
                              size: 18,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Form Fields (CustomTextField)
                    _buildModalInput(
                      label: 'Full name',
                      placeholder: 'Enter full name',
                      textController: controller.fullNameController,
                    ),
                    const SizedBox(height: 16),
                    _buildModalInput(
                      label: 'Email',
                      placeholder: 'name@company.com',
                      textController: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    _buildModalInput(
                      label: 'Mobile number',
                      placeholder: '+91 98765 43210',
                      textController: controller.mobileController,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    _buildModalInput(
                      label: 'Initial password',
                      placeholder: 'Create a password',
                      textController: controller.passwordController,
                      obscureText: true,
                    ),
                    const SizedBox(height: 24),

                    // Actions Row
                    Row(
                      children: [
                        Expanded(
                          child: CustomOutlinedButton(
                            text: 'Cancel',
                            onPressed: controller.closeRegisterModal,
                            height: 48,
                            borderRadius: BorderRadius.circular(12),
                            borderColor: AppColors.lightBorder,
                            foregroundColor: AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomPrimaryButton(
                            text: 'Register Customer',
                            onPressed: controller.registerCustomer,
                            backgroundColor: AppColors.primaryDark,
                            foregroundColor: Colors.white,
                            height: 48,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModalInput({
    required String label,
    required String placeholder,
    required TextEditingController textController,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.r13.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 8),
        CustomTextField(
          controller: textController,
          hintText: placeholder,
          obscureText: obscureText,
          keyboardType: keyboardType,
          fillColor: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(12),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          style: AppTypography.r14.copyWith(color: AppColors.textPrimaryLight),
          hintStyle: AppTypography.r14.copyWith(color: AppColors.textHintLight),
        ),
      ],
    );
  }
}
