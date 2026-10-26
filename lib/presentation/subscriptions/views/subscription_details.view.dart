import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Subscription Details View for Subsyra.
///
/// Faithfully reproduces the clean SaaS design specification:
/// - Scheduled downgrade alert notice banner with "Keep Current Plan" action
/// - Summary card with plan layers icon, status badge, cycle progress bar,
///   and actions (Change Plan, Download Latest Invoice, Cancel Subscription)
/// - Two-column responsive layout:
///   - Left Column:
///     - Subscription information (9 metadata specs in a balanced 2-column grid)
///     - Billing history table with 4 historical invoices and PDF download actions
///   - Right Column:
///     - Customer profile card with avatar and profile navigation
///     - Payment method card with active card ending and update action
///     - Activity timeline with multi-colored ringed dots and connector lines.
class SubscriptionDetailsView extends GetView<SubscriptionsController> {
  const SubscriptionDetailsView({
    super.key,
    this.item,
    this.onBack,
    this.showStandaloneHeader = false,
  });

  /// The subscription item to inspect.
  /// Defaults to [SubscriptionsController.selectedSubscription] or the first mock item.
  final SubscriptionItem? item;

  /// Optional back navigation callback.
  final VoidCallback? onBack;

  /// Whether to render a local topbar (used if viewed outside LandingScreen).
  final bool showStandaloneHeader;

  SubscriptionItem _resolveItem() {
    if (item != null) return item!;
    if (controller.selectedSubscription.value != null) {
      return controller.selectedSubscription.value!;
    }
    return SubscriptionsController.defaultSubscriptions.first;
  }

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      controller.clearSelectedSubscription();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final subscription = _resolveItem();

    return ColoredBox(
      color: Colors.white,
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
  // 0. Standalone Header (Optional fallback when outside LandingScreen)
  // ---------------------------------------------------------------------------
  Widget _buildStandaloneHeader(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
    return Row(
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
                color: AppColors.textPrimaryLight,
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
    return Container(
      decoration: BoxDecoration(
        color: AppColors.infoContainer, // #eff6ff
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // White 44x44 calendar icon container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.calendar,
              size: 20,
              color: AppColors.infoText, // #1d4ed8
            ),
          ),
          const SizedBox(width: 16),
          // Notice text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Downgrade scheduled',
                  style: AppTypography.r14.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.infoText, // #1d4ed8
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'This plan will automatically change to Growth on 10.11.2026.',
                  style: AppTypography.r13.copyWith(
                    color: AppColors.textSecondaryLight, // #5b6070
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Keep Current Plan button
          OutlinedButton(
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
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimaryLight,
              side: const BorderSide(color: Color(0xFFC9D8F5)),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            child: const Text('Keep Current Plan'),
          ),
        ],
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
    // Formatted price string e.g. "₹4,999" and cadence "/ month"
    final cleanPrice = subscription.price.contains('/')
        ? subscription.price.split('/').first.trim()
        : subscription.price;
    final cadenceUnit = subscription.cadence.toLowerCase() == 'annual'
        ? '/ year'
        : '/ month';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.all(24),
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
                        color: Colors.white,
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
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.successContainer, // #e8f8ee
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  subscription.status,
                                  style: AppTypography.r11.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.successText, // #15803d
                                  ),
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
                        color: AppColors.textPrimaryLight,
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
              // Progress Bar (10px height, 48% filled with #ff9a2e)
              Container(
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground, // #f3f4f6
                  borderRadius: BorderRadius.circular(6),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        Container(
                          width: constraints.maxWidth * 0.48,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange, // #ff9a2e
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    );
                  },
                ),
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
                          text: 'Next renewal ',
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
                // Change Plan (dark button #0a0a0a)
                ElevatedButton(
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('Change Plan'),
                ),
                const SizedBox(width: 12),
                // Download Latest Invoice (outlined button)
                OutlinedButton(
                  onPressed: () =>
                      controller.onViewInvoicesForItem(subscription),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimaryLight,
                    side: const BorderSide(color: AppColors.lightBorder),
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('Download Latest Invoice'),
                ),
                const Spacer(),
                // Cancel Subscription link (red underlined text)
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
                        color: AppColors.dangerText, // #b91c1c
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
  Widget _buildLeftColumn(
    BuildContext context,
    SubscriptionItem subscription,
  ) {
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
    // 9 metadata specifications
    final itemsLeft = [
      {'label': 'Subscription ID', 'value': subscription.id},
      {'label': 'Billing cadence', 'value': 'Monthly (every 1 month)'},
      {
        'label': 'Current cycle',
        'value': subscription.cycle.contains('→')
            ? subscription.cycle
            : '10.10.2026 → 10.11.2026'
      },
      {'label': 'Auto-renew', 'value': 'On'},
      {'label': 'Customer since', 'value': '10.03.2026'},
    ];

    final itemsRight = [
      {'label': 'Plan', 'value': subscription.plan},
      {'label': 'Price', 'value': '₹4,999 / month'},
      {'label': 'Next renewal', 'value': '10.11.2026'},
      {'label': 'Scheduled change', 'value': 'Growth on 10.11.2026'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subscription information',
            style: AppTypography.h3.copyWith(
              fontSize: AppScale.font(20),
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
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
                            .map((item) => _buildInfoField(
                                  label: item['label']!,
                                  value: item['value']!,
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: itemsRight
                            .map((item) => _buildInfoField(
                                  label: item['label']!,
                                  value: item['value']!,
                                ))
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
                    .map((item) => _buildInfoField(
                          label: item['label']!,
                          value: item['value']!,
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField({required String label, required String value}) {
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
              color: AppColors.textPrimaryLight,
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
    final mockInvoices = [
      {
        'id': 'INV-2026-0108',
        'date': '10.10.2026',
        'amount': '₹4,999.00',
        'status': 'Paid'
      },
      {
        'id': 'INV-2026-0097',
        'date': '10.09.2026',
        'amount': '₹4,999.00',
        'status': 'Paid'
      },
      {
        'id': 'INV-2026-0086',
        'date': '10.08.2026',
        'amount': '₹4,999.00',
        'status': 'Paid'
      },
      {
        'id': 'INV-2026-0075',
        'date': '10.07.2026',
        'amount': '₹4,999.00',
        'status': 'Paid'
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with "View all invoices" action
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Billing history',
                  style: AppTypography.h3.copyWith(
                    fontSize: AppScale.font(20),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                TextButton(
                  onPressed: controller.onViewInvoices,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.lightInputBackground,
                    foregroundColor: AppColors.textPrimaryLight,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: AppTypography.r12.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  child: const Text('View all invoices'),
                ),
              ],
            ),
          ),

          // Invoices Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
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
                      inv['id']!,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Text(
                      inv['date']!,
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Text(
                      inv['amount']!,
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 10,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          inv['status']!,
                          style: AppTypography.r11.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.successText,
                          ),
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
                        color: AppColors.textPrimaryLight,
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
    final initial = subscription.customer.isNotEmpty
        ? subscription.customer[0].toUpperCase()
        : 'N';
    final email =
        'billing@${subscription.customer.toLowerCase().replaceAll(' ', '').replaceAll('.', '')}.example';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Customer',
            style: AppTypography.h3.copyWith(
              fontSize: AppScale.font(20),
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: AppTypography.r16.copyWith(
                    fontSize: AppScale.font(15),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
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
                        color: AppColors.textPrimaryLight,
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
          OutlinedButton(
            onPressed: () {
              Get.snackbar(
                'Customer Profile',
                'Navigating to profile for ${subscription.customer}...',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppColors.primaryDark,
                colorText: Colors.white,
                margin: const EdgeInsets.all(16),
                borderRadius: AppRadius.input,
              );
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textPrimaryLight,
              side: const BorderSide(color: AppColors.lightBorder),
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            child: const Text('View customer profile'),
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
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment method',
            style: AppTypography.h3.copyWith(
              fontSize: AppScale.font(20),
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppColors.lightBorder),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.creditCard,
                  size: 20,
                  color: AppColors.textPrimaryLight,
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
                        color: AppColors.textPrimaryLight,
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
              TextButton(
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
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.lightInputBackground,
                  foregroundColor: AppColors.textPrimaryLight,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: AppTypography.r12.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Text('Update'),
              ),
            ],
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
    final events = [
      {
        'title': 'Downgrade scheduled',
        'text': 'Plan will change to Growth at the end of this cycle.',
        'date': '24.10.2026',
        'dot': AppColors.accentOrange, // #ff9a2e
        'ring': AppColors.warningContainer, // #fff0e6
        'hasLine': true,
      },
      {
        'title': 'Subscription renewed',
        'text': '₹4,999 paid, invoice INV-2026-0108.',
        'date': '10.10.2026',
        'dot': AppColors.primaryDark, // #0a0a0a
        'ring': AppColors.lightBorder, // #e9eaee
        'hasLine': true,
      },
      {
        'title': 'Subscription renewed',
        'text': '₹4,999 paid, invoice INV-2026-0097.',
        'date': '10.09.2026',
        'dot': AppColors.primaryDark,
        'ring': AppColors.lightBorder,
        'hasLine': true,
      },
      {
        'title': 'Subscription created',
        'text': 'Started on the Enterprise plan.',
        'date': '10.03.2026',
        'dot': AppColors.primaryDark,
        'ring': AppColors.lightBorder,
        'hasLine': false,
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Activity',
            style: AppTypography.h3.copyWith(
              fontSize: AppScale.font(20),
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: events.map((event) {
              final dotColor = event['dot'] as Color;
              final ringColor = event['ring'] as Color;
              final hasLine = event['hasLine'] as bool;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline Dot & Connecting Line
                    SizedBox(
                      width: 14,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 4),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ringColor,
                                width: 2,
                              ),
                            ),
                          ),
                          if (hasLine)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                color: AppColors.lightBorder,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Timeline Content
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event['title'] as String,
                              style: AppTypography.r13.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              event['text'] as String,
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              event['date'] as String,
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
