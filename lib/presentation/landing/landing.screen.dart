import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/dashboard/dashboard.screen.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/planPricing/controllers/plan_pricing.controller.dart';
import 'package:subsyra/presentation/planPricing/plan_pricing.screen.dart';
import 'package:subsyra/presentation/subscriptions/controllers/subscriptions.controller.dart';
import 'package:subsyra/presentation/subscriptions/subscriptions.screen.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Landing App Shell Screen for Subsyra.
///
/// Houses the master layout:
/// - Collapsible navigation sidebar (and mobile drawer)
/// - Topbar with dynamic title, search, notifications, and profile action
/// - Changeable content area hosting Dashboard, Subscriptions, Customers,
///   Invoices, Payments, Analytics, and Settings modules.
///
/// Fully theme-driven: all colors, surfaces, and typographies are resolved
/// through [Theme.of], [AppColors], [AppTypography], and [AppRadius] according
/// to clean_code.mdc.
class LandingScreen extends GetView<LandingController> {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: isDesktop ? null : _buildDrawer(context),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) =>
              _buildBody(scaffoldContext, isDesktop: isDesktop),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Master Shell Layout Builders
  // ---------------------------------------------------------------------------
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Obx(
        () => CustomSidebar(
          isCollapsed: false,
          currentRoute: controller.currentRoute.value,
          onSupportPressed: controller.onSupportPressed,
          onItemSelected: (item) {
            controller.onNavigate(item.route);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, {required bool isDesktop}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isDesktop) _buildSidebar(context),
        Expanded(child: _buildMainColumn(context, isDesktop: isDesktop)),
      ],
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return Obx(
      () => CustomSidebar(
        isCollapsed: controller.isSidebarCollapsed.value,
        onToggleCollapse: controller.toggleSidebar,
        currentRoute: controller.currentRoute.value,
        onSupportPressed: controller.onSupportPressed,
        onItemSelected: (item) => controller.onNavigate(item.route),
      ),
    );
  }

  Widget _buildMainColumn(BuildContext context, {required bool isDesktop}) {
    return Column(
      children: [
        _buildTopbar(context, isDesktop: isDesktop),
        Expanded(child: _buildChangeableContent(context, isDesktop: isDesktop)),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Topbar Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildTopbar(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);
    return Container(
      height: 80,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outline, width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildTopbarTitle(context, isDesktop: isDesktop),
          const SizedBox(width: 8),
          _buildTopbarActions(context, isDesktop: isDesktop),
        ],
      ),
    );
  }

  Widget _buildTopbarTitle(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);
    return Expanded(
      child: Obx(() {
        final isSubscriptions =
            controller.currentRoute.value == Routes.subscriptions;
        final hasSubController =
            isSubscriptions && Get.isRegistered<SubscriptionsController>();
        final subController = hasSubController
            ? Get.find<SubscriptionsController>()
            : null;
        final isCreatingSub =
            subController?.isCreatingSubscription.value == true;
        final hasSelectedSub =
            subController?.selectedSubscription.value != null;

        if (isCreatingSub) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: subController!.cancelCreateSubscription,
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
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Subscription',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2.copyWith(
                        fontSize: AppScale.font(isDesktop ? 26 : 22),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Subscriptions / Add New Subscription',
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

        if (hasSelectedSub) {
          final selected = subController!.selectedSubscription.value!;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: subController.clearSelectedSubscription,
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
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subscription Details',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.h2.copyWith(
                        fontSize: AppScale.font(isDesktop ? 26 : 22),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Subscriptions / ${selected.id}',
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

        return Row(
          children: [
            if (!isDesktop) ...[
              IconButton(
                icon: Icon(Icons.menu, color: theme.colorScheme.onSurface),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.currentTitle,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.h2.copyWith(
                      fontSize: AppScale.font(isDesktop ? 26 : 22),
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (controller.currentSubtitle != null && isDesktop) ...[
                    const SizedBox(height: 2),
                    Text(
                      controller.currentSubtitle!,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTopbarActions(BuildContext context, {required bool isDesktop}) {
    return Obx(() {
      final isSubscriptions =
          controller.currentRoute.value == Routes.subscriptions;
      final isPlans = controller.currentRoute.value == Routes.plans;
      final isDetailOrAdd =
          isSubscriptions &&
          Get.isRegistered<SubscriptionsController>() &&
          (Get.find<SubscriptionsController>().selectedSubscription.value !=
                  null ||
              Get.find<SubscriptionsController>().isCreatingSubscription.value);

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isSubscriptions && !isDetailOrAdd) ...[
            _buildNewSubscriptionButton(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (isPlans && isDesktop) ...[
            _buildPlansPreviewAsSwitcher(context),
            const SizedBox(width: 12),
          ] else if (!isSubscriptions && isDesktop) ...[
            _buildSearchInput(context),
            const SizedBox(width: 12),
          ],
          _buildNotificationButton(context),
          const SizedBox(width: 12),
          _buildAccountButton(context),
        ],
      );
    });
  }

  Widget _buildPlansPreviewAsSwitcher(BuildContext context) {
    if (!Get.isRegistered<PlanPricingController>()) return const SizedBox.shrink();
    final planController = Get.find<PlanPricingController>();

    const options = [
      ('none', 'New visitor'),
      ('starter-trial', 'Starter trial'),
      ('growth', 'Growth'),
      ('enterprise', 'Enterprise'),
    ];

    return Obx(() {
      final currentView = planController.viewAs.value;
      return Row(
        mainAxisSize: MainAxisSize.min,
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
                  onTap: () => planController.setViewAs(opt.$1),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primaryDark : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      opt.$2,
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.textPrimaryLight,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildNewSubscriptionButton(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomPrimaryButton(
      text: isDesktop ? 'New Subscription' : null,
      iconData: LucideIcons.plus,
      tooltip: isDesktop ? null : 'New Subscription',
      onPressed: () {
        if (Get.isRegistered<SubscriptionsController>()) {
          Get.find<SubscriptionsController>().onNewSubscription();
        }
      },
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
    );
  }

  Widget _buildSearchInput(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 256,
      child: CustomTextField(
        controller: controller.searchController,
        onChanged: (val) => controller.searchQuery.value = val,
        hintText: 'Search...',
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

  Widget _buildNotificationButton(BuildContext context) {
    return CustomOutlinedButton(
      width: 44,
      height: 44,
      iconData: LucideIcons.bell,
      iconSize: 18,
      tooltip: 'Notifications',
      onPressed: () {},
    );
  }

  Widget _buildAccountButton(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(AppRadius.input),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(AppRadius.input),
        ),
        alignment: Alignment.center,
        child: Icon(
          LucideIcons.user,
          size: 18,
          color: theme.colorScheme.onPrimary,
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Changeable Content Slot (Dashboard, Subscriptions, Customers, Invoices, etc.)
  // ---------------------------------------------------------------------------
  Widget _buildChangeableContent(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Obx(() {
      final route = controller.currentRoute.value;
      switch (route) {
        case Routes.subscriptions:
          return const SubscriptionsScreen();
        case Routes.plans:
          return const PlanPricingScreen();
        case Routes.customers:
          return _buildModulePlaceholder(
            context,
            title: 'Customers',
            icon: LucideIcons.users,
            description:
                'View subscriber profiles, payment histories, active cards, and customer lifecycles.',
            isDesktop: isDesktop,
          );
        case Routes.invoices:
          return _buildModulePlaceholder(
            context,
            title: 'Invoices',
            icon: LucideIcons.fileText,
            description:
                'Track issued invoices, tax breakdown receipts, overdue notices, and automated reminders.',
            isDesktop: isDesktop,
          );
        case Routes.payments:
          return _buildModulePlaceholder(
            context,
            title: 'Payments',
            icon: LucideIcons.creditCard,
            description:
                'Audit payment gateway transactions, settlements, chargebacks, and refund records.',
            isDesktop: isDesktop,
          );
        case Routes.analytics:
          return _buildModulePlaceholder(
            context,
            title: 'Analytics',
            icon: LucideIcons.trendingUp,
            description:
                'Monitor MRR / ARR growth, cohort retention curves, churn analytics, and forecasts.',
            isDesktop: isDesktop,
          );
        case Routes.settings:
          return _buildModulePlaceholder(
            context,
            title: 'Settings',
            icon: LucideIcons.sliders,
            description:
                'Configure billing preferences, payment gateways, tax rules, webhooks, and team access.',
            isDesktop: isDesktop,
          );
        case Routes.dashboard:
        default:
          return const DashboardScreen();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Module Placeholder View (for routes awaiting dedicated feature views)
  // ---------------------------------------------------------------------------
  Widget _buildModulePlaceholder(
    BuildContext context, {
    required String title,
    required IconData icon,
    required String description,
    required bool isDesktop,
  }) {
    final theme = Theme.of(context);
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
            Text(
              title,
              style: AppTypography.h2.copyWith(
                fontSize: AppScale.font(22),
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            CustomPrimaryCard(
              width: double.infinity,
              padding: EdgeInsets.all(isDesktop ? 36 : 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.lightInputBackground,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      icon,
                      size: 26,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: AppTypography.h3.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(
                      description,
                      textAlign: TextAlign.center,
                      style: AppTypography.r14Relaxed.copyWith(
                        fontSize: AppScale.font(13.5),
                        color: AppColors.textSecondaryLight,
                        height: 1.5,
                      ),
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
}
