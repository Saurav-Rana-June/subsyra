import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/customers/controllers/customer_details.controller.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Customer Details 360° View for Subsyra.
///
/// Adheres strictly to clean_code.mdc:
/// - Pure declarative UI extending [GetView<CustomerDetailsController>].
/// - 100% centralized widget catalog reuse ([CustomPrimaryCard], [CustomFilterTabs],
///   [CustomProgressBar], [CustomStatusBadge], [CustomInfoBanner], [CustomUserAvatar],
///   [CustomPrimaryButton], [CustomOutlinedButton], [CustomTextButton], [CustomTextField]).
/// - Top-level theme driven: zero raw hex literals or hardcoded font configs.
class CustomerDetailsView extends GetView<CustomerDetailsController> {
  const CustomerDetailsView({
    super.key,
    this.item,
    this.onBack,
    this.showStandaloneHeader = false,
  });

  /// The customer record to inspect.
  final CustomerItem? item;

  /// Back navigation callback.
  final VoidCallback? onBack;

  /// Whether to render a local topbar (used if viewed outside LandingScreen shell).
  final bool showStandaloneHeader;

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else if (Get.isRegistered<CustomersController>()) {
      Get.find<CustomersController>().clearSelectedCustomer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    if (item != null) {
      controller.setCustomer(item);
    }

    return ColoredBox(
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showStandaloneHeader) ...[
                      _buildStandaloneHeader(context, isDesktop: isDesktop),
                      const SizedBox(height: 20),
                    ],
                    _buildNoticeBanner(context),
                    _buildProfileHeaderCard(context, isDesktop: isDesktop),
                    const SizedBox(height: 20),
                    _buildTabs(context),
                    const SizedBox(height: 16),
                    _buildTabContent(context, isDesktop: isDesktop),
                  ],
                ),
              ),
            ),
          ),

          // Overlays: Modals & Drawer
          Obx(() {
            if (controller.isEditModalOpen.value) {
              return _buildEditProfileModal(context);
            }
            if (controller.isCancelModalOpen.value) {
              return _buildCancelSubscriptionModal(context);
            }
            if (controller.isRefundModalOpen.value) {
              return _buildIssueRefundModal(context);
            }
            if (controller.selectedInvoice.value != null) {
              return _buildInvoiceDrawer(context);
            }
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Standalone Header
  // ---------------------------------------------------------------------------
  Widget _buildStandaloneHeader(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Obx(() {
      final name = controller.profile.value.name;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => _handleBack(context),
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
                    size: 18,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Details',
                    style: AppTypography.h2.copyWith(
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  InkWell(
                    onTap: () => _handleBack(context),
                    child: Text(
                      'Customers / $name',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          CustomOutlinedButton(
            text: isDesktop ? 'Edit Profile' : null,
            iconData: LucideIcons.edit2,
            iconSize: 16,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            onPressed: controller.openEditModal,
          ),
        ],
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Notice Banner (CustomInfoBanner)
  // ---------------------------------------------------------------------------
  Widget _buildNoticeBanner(BuildContext context) {
    return Obx(() {
      if (!controller.hasNotice) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: CustomInfoBanner.success(
          title: controller.noticeMessage.value,
          onClose: controller.dismissNotice,
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // 1. Profile Header Card
  // ---------------------------------------------------------------------------
  Widget _buildProfileHeaderCard(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Obx(() {
      final p = controller.profile.value;
      final isSubActive = controller.isSubActive;

      final avatarWidget = Stack(
        clipBehavior: Clip.none,
        children: [
          CustomUserAvatar(
            initials: p.initial,
            size: 80,
            fontSize: 32,
            fontWeight: FontWeight.w600,
            borderRadius: BorderRadius.circular(22),
            backgroundColor: AppColors.primaryDark,
            textColor: Colors.white,
          ),
          Positioned(
            right: -6,
            bottom: -6,
            child: InkWell(
              onTap: controller.removeProfilePicture,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.lightBorder),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.trash2,
                  size: 14,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
          ),
        ],
      );

      final profileInfoWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                p.name,
                style: AppTypography.h2.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              CustomStatusBadge(
                label: p.role.toUpperCase(),
                backgroundColor: AppColors.lightInputBackground,
                textColor: AppColors.textPrimaryLight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                borderRadius: BorderRadius.circular(6),
                textStyle: AppTypography.r10.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              CustomStatusBadge(
                label: isSubActive ? 'Active' : 'Cancelled',
                backgroundColor: isSubActive
                    ? AppColors.successContainer
                    : AppColors.lightInputBackground,
                textColor: isSubActive
                    ? AppColors.successText
                    : AppColors.textSecondaryLight,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                borderRadius: BorderRadius.circular(6),
                textStyle: AppTypography.r11.copyWith(
                  fontWeight: FontWeight.w500,
                  color: isSubActive
                      ? AppColors.successText
                      : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.mail,
                    size: 16,
                    color: AppColors.textSecondaryLight,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    p.email,
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.phone,
                    size: 16,
                    color: AppColors.textSecondaryLight,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    p.mobile,
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );

      final metricChips = [
        _buildMetricChip('Total spent', p.totalSpent),
        _buildMetricChip('Customer since', p.customerSince),
      ];

      return CustomPrimaryCard(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  avatarWidget,
                  const SizedBox(width: 24),
                  Expanded(child: profileInfoWidget),
                  const SizedBox(width: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      metricChips[0],
                      const SizedBox(width: 12),
                      metricChips[1],
                    ],
                  ),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    avatarWidget,
                    const SizedBox(width: 20),
                    Expanded(child: profileInfoWidget),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(spacing: 12, runSpacing: 12, children: metricChips),
              ],
            );
          },
        ),
      );
    });
  }

  Widget _buildMetricChip(String label, String value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 136),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.lightInputBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.lightBorderSubtle.withValues(alpha: 0.8),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.h3.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Tabs Selector (CustomFilterTabs)
  // ---------------------------------------------------------------------------
  Widget _buildTabs(BuildContext context) {
    return Obx(() {
      return CustomFilterTabs.fromStrings(
        tabs: CustomerDetailsController.tabs,
        selectedTab: controller.selectedTab.value,
        onTabSelected: controller.setTab,
        countBuilder: controller.getTabCount,
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Tab Content Switcher
  // ---------------------------------------------------------------------------
  Widget _buildTabContent(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      switch (controller.selectedTab.value) {
        case 'Subscriptions':
          return _buildSubscriptionsTab(context, isDesktop: isDesktop);
        case 'Invoices':
          return _buildInvoicesTab(context, isDesktop: isDesktop);
        case 'Payments':
          return _buildPaymentsTab(context, isDesktop: isDesktop);
        case 'Activity':
          return _buildActivityTab(context, isDesktop: isDesktop);
        case 'Profile':
        default:
          return _buildProfileTab(context, isDesktop: isDesktop);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Tab 1: Profile (Account Information)
  // ---------------------------------------------------------------------------
  Widget _buildProfileTab(BuildContext context, {required bool isDesktop}) {
    final p = controller.profile.value;
    final rows = [
      {'label': 'Customer ID', 'value': p.id},
      {'label': 'Full name', 'value': p.name},
      {'label': 'Email', 'value': p.email},
      {'label': 'Mobile number', 'value': p.mobile},
      {'label': 'Address', 'value': p.address},
      {'label': 'Role', 'value': p.role},
      {'label': 'Customer since', 'value': p.customerSince},
    ];

    return CustomPrimaryCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Account information',
                style: AppTypography.h3.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              CustomOutlinedButton(
                text: 'Edit Profile',
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                onPressed: controller.openEditModal,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows.asMap().entries.map((entry) {
            final isLast = entry.key == rows.length - 1;
            return _buildProfileInfoRow(
              entry.value['label']!,
              entry.value['value']!,
              isLast: isLast,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildProfileInfoRow(
    String label,
    String value, {
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(
                bottom: BorderSide(color: AppColors.lightBorderSubtle),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 180,
            child: Text(
              label,
              style: AppTypography.r13.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 2: Subscriptions
  // ---------------------------------------------------------------------------
  Widget _buildSubscriptionsTab(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Active Subscription Card
        _buildActiveSubscriptionCard(context, isDesktop: isDesktop),
        const SizedBox(height: 16),

        // Subscription History Card
        _buildSubscriptionHistoryCard(context, isDesktop: isDesktop),
      ],
    );
  }

  Widget _buildActiveSubscriptionCard(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final isSubActive = controller.isSubActive;
    final renewText = controller.renewText;
    final periodEndLabel = controller.periodEndLabel;

    return CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Plan title & Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.lightBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.layers,
                      size: 22,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Enterprise Plan',
                            style: AppTypography.h3.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(width: 12),
                          CustomStatusBadge(
                            label: isSubActive ? 'Active' : 'Cancelled',
                            backgroundColor: isSubActive
                                ? AppColors.successContainer
                                : AppColors.lightInputBackground,
                            textColor: isSubActive
                                ? AppColors.successText
                                : AppColors.textSecondaryLight,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '#SUB-1042 · Billed monthly · $renewText',
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              RichText(
                textAlign: TextAlign.right,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '₹4,999',
                      style: AppTypography.h1.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    TextSpan(
                      text: ' / month',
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

          // Billing Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Current billing period',
                    style: AppTypography.r12.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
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
              const CustomProgressBar(
                value: 0.48,
                height: 10,
                progressColor: AppColors.accentOrange,
                trackColor: AppColors.lightInputBackground,
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Started ',
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        TextSpan(
                          text: '10.10.2026',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '$periodEndLabel ',
                          style: AppTypography.r13.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        TextSpan(
                          text: '10.11.2026',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimaryLight,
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

          // Action Footer
          Container(
            padding: const EdgeInsets.only(top: 20),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AppColors.lightBorderSubtle),
              ),
            ),
            child: Row(
              children: [
                if (isSubActive) ...[
                  CustomPrimaryButton(
                    text: 'Change Plan',
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    onPressed: () => Get.toNamed('/plans'),
                  ),
                  const Spacer(),
                  CustomTextButton(
                    text: 'Cancel Subscription',
                    foregroundColor: AppColors.danger,
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    onPressed: controller.openCancelModal,
                  ),
                ] else ...[
                  CustomPrimaryButton(
                    text: 'Reactivate Subscription',
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    onPressed: controller.reactivateSubscription,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionHistoryCard(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final history = controller.subscriptionHistory;

    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              'Subscription history',
              style: AppTypography.h3.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = math.max(constraints.maxWidth, 720.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.lightBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 14,
                              child: Text(
                                'Subscription',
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
                                'Period',
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 10,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'Status',
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // History Rows
                      ...history.asMap().entries.map((entry) {
                        final h = entry.value;
                        final isLast = entry.key == history.length - 1;
                        return Container(
                          constraints: const BoxConstraints(minHeight: 60),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            border: isLast
                                ? null
                                : const Border(
                                    bottom: BorderSide(
                                      color: AppColors.lightBorderSubtle,
                                    ),
                                  ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 14,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      h.plan,
                                      style: AppTypography.r13.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    Text(
                                      h.id,
                                      style: AppTypography.r12.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 10,
                                child: Text(
                                  h.billing,
                                  style: AppTypography.r13.copyWith(
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 15,
                                child: Text(
                                  h.period,
                                  style: AppTypography.r13.copyWith(
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 10,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: CustomStatusBadge(
                                    label: h.status,
                                    backgroundColor: h.backgroundColor,
                                    textColor: h.foregroundColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 3: Invoices
  // ---------------------------------------------------------------------------
  Widget _buildInvoicesTab(BuildContext context, {required bool isDesktop}) {
    final invoices = controller.invoicesList;

    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              'Invoices & billing ledger',
              style: AppTypography.h3.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = math.max(constraints.maxWidth, 980.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.lightBorder),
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
                              flex: 12,
                              child: Text(
                                'Issued / Due',
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 10,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Text(
                                  'Subtotal',
                                  textAlign: TextAlign.right,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 10,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Text(
                                  'Tax (18%)',
                                  textAlign: TextAlign.right,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 10,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 24),
                                child: Text(
                                  'Total',
                                  textAlign: TextAlign.right,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 11,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Text(
                                  'Status',
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 140,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'Actions',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondaryLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Invoice Rows
                      ...invoices.asMap().entries.map((entry) {
                        final inv = entry.value;
                        final isLast = entry.key == invoices.length - 1;
                        return Container(
                          constraints: const BoxConstraints(minHeight: 68),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            border: isLast
                                ? null
                                : const Border(
                                    bottom: BorderSide(
                                      color: AppColors.lightBorderSubtle,
                                    ),
                                  ),
                          ),
                          child: Row(
                            children: [
                              // Number & Paid Label
                              Expanded(
                                flex: 14,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      inv.number,
                                      style: AppTypography.r13.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    Text(
                                      inv.paidLabel,
                                      style: AppTypography.r12.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Issued / Due
                              Expanded(
                                flex: 12,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      inv.issued,
                                      style: AppTypography.r13.copyWith(
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    Text(
                                      'Due ${inv.due}',
                                      style: AppTypography.r12.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Subtotal
                              Expanded(
                                flex: 10,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: Text(
                                    inv.subtotalFormatted,
                                    textAlign: TextAlign.right,
                                    style: AppTypography.r13.copyWith(
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),

                              // Tax
                              Expanded(
                                flex: 10,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: Text(
                                    inv.taxFormatted,
                                    textAlign: TextAlign.right,
                                    style: AppTypography.r13.copyWith(
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),

                              // Total
                              Expanded(
                                flex: 10,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 24),
                                  child: Text(
                                    inv.totalFormatted,
                                    textAlign: TextAlign.right,
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),

                              // Status Badge
                              Expanded(
                                flex: 11,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: CustomStatusBadge(
                                      label: inv.status,
                                      backgroundColor:
                                          inv.statusBackgroundColor,
                                      textColor: inv.statusForegroundColor,
                                      border: inv.statusBorder != null
                                          ? Border.fromBorderSide(
                                              inv.statusBorder!,
                                            )
                                          : null,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),

                              // Action Buttons: PDF + View
                              SizedBox(
                                width: 140,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      constraints: const BoxConstraints(
                                        minWidth: 36,
                                        minHeight: 36,
                                      ),
                                      padding: const EdgeInsets.all(6),
                                      icon: const Icon(
                                        LucideIcons.download,
                                        size: 16,
                                      ),
                                      color: AppColors.textPrimaryLight,
                                      tooltip: 'Download PDF',
                                      onPressed: () => controller.showNotice(
                                        'Downloading ${inv.number} PDF...',
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    CustomOutlinedButton(
                                      text: 'View',
                                      height: 36,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      fontSize: 12,
                                      onPressed: () =>
                                          controller.openInvoiceDrawer(inv),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 4: Payments
  // ---------------------------------------------------------------------------
  Widget _buildPaymentsTab(BuildContext context, {required bool isDesktop}) {
    final payments = controller.paymentsList;

    return CustomPrimaryCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Text(
              'Payments & refund history',
              style: AppTypography.h3.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final tableWidth = math.max(constraints.maxWidth, 1020.0);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.lightBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 17,
                              child: Text(
                                'Order / Payment ID',
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 11,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Text(
                                  'Amount',
                                  textAlign: TextAlign.right,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 11,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 16),
                                child: Text(
                                  'Method',
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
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
                              flex: 13,
                              child: Text(
                                'Refund',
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
                            const SizedBox(
                              width: 140,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'Actions',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondaryLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Payment Rows
                      ...payments.asMap().entries.map((entry) {
                        final p = entry.value;
                        final isLast = entry.key == payments.length - 1;
                        return Container(
                          constraints: const BoxConstraints(minHeight: 68),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            border: isLast
                                ? null
                                : const Border(
                                    bottom: BorderSide(
                                      color: AppColors.lightBorderSubtle,
                                    ),
                                  ),
                          ),
                          child: Row(
                            children: [
                              // Order & Payment ID
                              Expanded(
                                flex: 17,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      p.orderId,
                                      style: AppTypography.r12.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    Text(
                                      p.paymentId,
                                      style: AppTypography.r12.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Amount
                              Expanded(
                                flex: 11,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 20),
                                  child: Text(
                                    p.amountFormatted,
                                    textAlign: TextAlign.right,
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),

                              // Method
                              Expanded(
                                flex: 11,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 16),
                                  child: Text(
                                    p.method,
                                    style: AppTypography.r13.copyWith(
                                      color: AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),

                              // Status
                              Expanded(
                                flex: 10,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: CustomStatusBadge(
                                    label: p.status,
                                    backgroundColor: p.statusBackgroundColor,
                                    textColor: p.statusForegroundColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),

                              // Refund Badge
                              Expanded(
                                flex: 13,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: CustomStatusBadge(
                                    label: p.refundLabel,
                                    backgroundColor: p.refundBackgroundColor,
                                    textColor: p.refundForegroundColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),

                              // Date
                              Expanded(
                                flex: 10,
                                child: Text(
                                  p.date,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                              ),

                              // Action: Issue Refund
                              SizedBox(
                                width: 140,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: p.canRefund
                                      ? CustomOutlinedButton(
                                          text: 'Issue Refund',
                                          height: 36,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          fontSize: 12,
                                          foregroundColor: AppColors.danger,
                                          borderColor: AppColors.lightBorder,
                                          onPressed: () =>
                                              controller.openRefundModal(p),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab 5: Activity
  // ---------------------------------------------------------------------------
  Widget _buildActivityTab(BuildContext context, {required bool isDesktop}) {
    final events = controller.activityEvents;

    return CustomPrimaryCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Activity & audit trail',
            style: AppTypography.h3.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          ...events.asMap().entries.map((entry) {
            final idx = entry.key;
            final event = entry.value;
            final isLast = idx == events.length - 1;
            return _buildTimelineEventRow(idx, event, isLast: isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineEventRow(
    int index,
    CustomerActivityEvent event, {
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dot Indicator and vertical connector line
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.lightBorder),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: event.dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 1, color: AppColors.lightBorder),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Content body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        event.type,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        '${event.time} · IP ${event.ip}',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.text,
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Metadata expand toggle
                  InkWell(
                    onTap: () => controller.toggleEventMetadata(index),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            event.isExpanded
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: 14,
                            color: AppColors.textPrimaryLight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            event.isExpanded
                                ? 'Hide metadata'
                                : 'Show metadata',
                            style: AppTypography.r12.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Metadata JSON Box
                  if (event.isExpanded) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.lightInputBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SelectableText(
                        event.jsonMetadata,
                        style: AppTypography.r12.copyWith(
                          fontFamily: 'monospace',
                          height: 1.6,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Modal 1: Edit Profile Dialog
  // ---------------------------------------------------------------------------
  Widget _buildEditProfileModal(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: controller.editFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Edit profile',
                                  style: AppTypography.h3.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Update the customer\'s name, email, mobile number and address.',
                                  style: AppTypography.r13.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.x, size: 18),
                            onPressed: controller.closeEditModal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: controller.editNameController,
                        label: 'Full name',
                        fillColor: AppColors.lightInputBackground,
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Name is required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: controller.editEmailController,
                        label: 'Email',
                        fillColor: AppColors.lightInputBackground,
                        validator: (v) => v == null || !v.contains('@')
                            ? 'Valid email required'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: controller.editMobileController,
                        label: 'Mobile number',
                        fillColor: AppColors.lightInputBackground,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: controller.editAddressController,
                        label: 'Address',
                        fillColor: AppColors.lightInputBackground,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: CustomOutlinedButton(
                              text: 'Cancel',
                              height: 48,
                              onPressed: controller.closeEditModal,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomPrimaryButton(
                              text: 'Save Changes',
                              height: 48,
                              backgroundColor: AppColors.primaryDark,
                              foregroundColor: Colors.white,
                              onPressed: controller.saveProfile,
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
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Modal 2: Cancel Subscription Dialog
  // ---------------------------------------------------------------------------
  Widget _buildCancelSubscriptionModal(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.45),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.dangerContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          LucideIcons.alertTriangle,
                          size: 20,
                          color: AppColors.danger,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cancel subscription?',
                              style: AppTypography.h3.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Enterprise Plan · #SUB-1042 for ${controller.profile.value.name}.',
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Option 1: End of period
                  Obx(() {
                    final sel = controller.cancelWhen.value == 'end';
                    return _buildCancelOptionTile(
                      title: 'At the end of the billing period',
                      description:
                          'Access continues until 10.11.2026. The customer will not be charged again.',
                      selected: sel,
                      onTap: () => controller.setCancelWhen('end'),
                    );
                  }),
                  const SizedBox(height: 10),

                  // Option 2: Immediately
                  Obx(() {
                    final sel = controller.cancelWhen.value == 'now';
                    return _buildCancelOptionTile(
                      title: 'Immediately',
                      description:
                          'Access ends right now. This can’t be undone.',
                      selected: sel,
                      onTap: () => controller.setCancelWhen('now'),
                    );
                  }),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: CustomOutlinedButton(
                          text: 'Keep Subscription',
                          height: 48,
                          onPressed: controller.closeCancelModal,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomPrimaryButton(
                          text: 'Confirm Cancellation',
                          height: 48,
                          backgroundColor: AppColors.danger,
                          foregroundColor: Colors.white,
                          onPressed: controller.confirmCancelSubscription,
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
    );
  }

  Widget _buildCancelOptionTile({
    required String title,
    required String description,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.lightBorder,
            width: selected ? 2.0 : 1.0,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.primaryDark
                      : AppColors.lightBorder,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.r14.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Modal 3: Issue Refund Dialog
  // ---------------------------------------------------------------------------
  Widget _buildIssueRefundModal(BuildContext context) {
    return Obx(() {
      final payment = controller.activeRefundPayment.value;
      if (payment == null) return const SizedBox.shrink();

      final isFull = controller.refundType.value == 'full';

      return Positioned.fill(
        child: Material(
          color: Colors.black.withValues(alpha: 0.45),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Issue refund',
                                  style: AppTypography.h3.copyWith(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${payment.paymentId} · ${payment.method}',
                                  style: AppTypography.r13.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.x, size: 18),
                            onPressed: controller.closeRefundModal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Balance summary card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.lightInputBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Amount paid',
                                  style: AppTypography.r13.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                                Text(
                                  payment.amountFormatted,
                                  style: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Already refunded',
                                  style: AppTypography.r13.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                                Text(
                                  payment.refundedFormatted,
                                  style: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Refundable balance',
                                  style: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '₹${payment.remainingRefundable.toStringAsFixed(2)}',
                                  style: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Full vs Partial segment
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.lightInputBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () => controller.setRefundType('full'),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isFull
                                        ? AppColors.primaryDark
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Full refund',
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: isFull
                                          ? Colors.white
                                          : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: InkWell(
                                onTap: () =>
                                    controller.setRefundType('partial'),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: !isFull
                                        ? AppColors.primaryDark
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Partial refund',
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: !isFull
                                          ? Colors.white
                                          : AppColors.textPrimaryLight,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Amount field
                      CustomTextField(
                        controller: controller.refundAmountController,
                        label: 'Refund amount (₹)',
                        enabled: !isFull,
                        fillColor: AppColors.lightInputBackground,
                      ),
                      if (controller.refundErrorText.value.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          controller.refundErrorText.value,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Reason textarea
                      CustomTextField(
                        controller: controller.refundReasonController,
                        label: 'Reason',
                        hintText: 'Why is this refund being issued?',
                        maxLines: 3,
                        fillColor: AppColors.lightInputBackground,
                      ),
                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: CustomOutlinedButton(
                              text: 'Cancel',
                              height: 48,
                              onPressed: controller.closeRefundModal,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomPrimaryButton(
                              text: 'Issue Refund',
                              height: 48,
                              backgroundColor: AppColors.primaryDark,
                              foregroundColor: Colors.white,
                              onPressed: controller.confirmRefund,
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
    });
  }

  // ---------------------------------------------------------------------------
  // Drawer: Invoice Detail Drawer
  // ---------------------------------------------------------------------------
  Widget _buildInvoiceDrawer(BuildContext context) {
    return Obx(() {
      final inv = controller.selectedInvoice.value;
      if (inv == null) return const SizedBox.shrink();

      return Positioned.fill(
        child: Material(
          color: Colors.black.withValues(alpha: 0.45),
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              width: 480,
              height: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              inv.number,
                              style: AppTypography.h3.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 8),
                            CustomStatusBadge(
                              label: inv.status,
                              backgroundColor: inv.statusBackgroundColor,
                              textColor: inv.statusForegroundColor,
                              border: inv.statusBorder != null
                                  ? Border.fromBorderSide(inv.statusBorder!)
                                  : null,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.x, size: 18),
                        onPressed: controller.closeInvoiceDrawer,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Billed To, Issued, Due
                  Wrap(
                    spacing: 24,
                    runSpacing: 16,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Billed to',
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.profile.value.name,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            controller.profile.value.email,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Issued',
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            inv.issued,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Due',
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            inv.due,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Ledger Card
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.lightBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          color: AppColors.lightInputBackground,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Description',
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                              Text(
                                'Amount',
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Enterprise Plan (monthly)',
                                    style: AppTypography.r13.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    inv.period,
                                    style: AppTypography.r12.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                inv.subtotalFormatted,
                                style: AppTypography.r13.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: AppColors.lightBorderSubtle,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Subtotal',
                                    style: AppTypography.r13.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                  Text(
                                    inv.subtotalFormatted,
                                    style: AppTypography.r13,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'GST (18%)',
                                    style: AppTypography.r13.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                  Text(
                                    inv.taxFormatted,
                                    style: AppTypography.r13,
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total',
                                    style: AppTypography.r14.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    inv.totalFormatted,
                                    style: AppTypography.h3.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    inv.paidLabel,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),

                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: CustomOutlinedButton(
                          text: 'Print',
                          height: 48,
                          onPressed: () => controller.showNotice(
                            'Printing ${inv.number}...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomPrimaryButton(
                          text: 'Download PDF',
                          height: 48,
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          onPressed: () => controller.showNotice(
                            'Downloading ${inv.number} PDF...',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
