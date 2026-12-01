import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/permissions/permissions.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/customers/controllers/customer_details.controller.dart';
import 'package:subsyra/presentation/customers/controllers/customers.controller.dart';
import 'package:subsyra/presentation/customers/customers.screen.dart';
import 'package:subsyra/presentation/dashboard/dashboard.screen.dart';
import 'package:subsyra/presentation/invoices/controllers/invoices.controller.dart';
import 'package:subsyra/presentation/invoices/invoices.screen.dart';
import 'package:subsyra/presentation/payment/controllers/payment.controller.dart';
import 'package:subsyra/presentation/payment/payment.screen.dart';
import 'package:subsyra/presentation/analytics/controllers/analytics.controller.dart';
import 'package:subsyra/presentation/analytics/analytics.screen.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/settings/settings.screen.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/profile/profile.screen.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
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
    final globalController = Get.find<GlobalController>();
    return Drawer(
      child: Obx(
        () => CustomSidebar(
          isCollapsed: false,
          currentRoute: controller.currentRoute.value,
          onSupportPressed: controller.onSupportPressed,
          items: CustomSidebar.navigationFor(globalController.role),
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
    final globalController = Get.find<GlobalController>();
    return Obx(
      () => CustomSidebar(
        isCollapsed: controller.isSidebarCollapsed.value,
        onToggleCollapse: controller.toggleSidebar,
        currentRoute: controller.currentRoute.value,
        onSupportPressed: controller.onSupportPressed,
        items: CustomSidebar.navigationFor(globalController.role),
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
                    color: AppColors.lightSurface,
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
                    color: AppColors.lightSurface,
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

        final isCustomers = controller.currentRoute.value == Routes.customers;
        final hasCustomerController =
            isCustomers && Get.isRegistered<CustomersController>();
        final custController = hasCustomerController
            ? Get.find<CustomersController>()
            : null;
        final selectedCustomer = custController?.selectedCustomer.value;

        if (selectedCustomer != null) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: custController!.clearSelectedCustomer,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.lightSurface,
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
                      'Customer Details',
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
                      'Customers / ${selectedCustomer.name}',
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
    final globalController = Get.find<GlobalController>();

    return Obx(() {
      final canCreateSubscription =
          globalController.can(AppFeature.subscriptionsCreate);
      final canCreateCustomer = globalController.can(AppFeature.customersCreate);
      final canEditCustomer = globalController.can(AppFeature.customersEdit);
      final canExportPayments = globalController.can(AppFeature.paymentsExport);
      final canUseAnalytics = globalController.can(AppFeature.analyticsView);
      final isSubscriptions =
          controller.currentRoute.value == Routes.subscriptions;
      final isCustomers = controller.currentRoute.value == Routes.customers;
      final isInvoices = controller.currentRoute.value == Routes.invoices;
      final isPayments = controller.currentRoute.value == Routes.payments;
      final isAnalytics = controller.currentRoute.value == Routes.analytics;
      final isSettings = controller.currentRoute.value == Routes.settings;
      final isDetailOrAdd =
          isSubscriptions &&
          Get.isRegistered<SubscriptionsController>() &&
          (Get.find<SubscriptionsController>().selectedSubscription.value !=
                  null ||
              Get.find<SubscriptionsController>().isCreatingSubscription.value);
      final isCustomerDetail =
          isCustomers &&
          Get.isRegistered<CustomersController>() &&
          Get.find<CustomersController>().selectedCustomer.value != null;

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canCreateSubscription && isSubscriptions && !isDetailOrAdd) ...[
            _buildNewSubscriptionButton(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (canEditCustomer && isCustomerDetail) ...[
            _buildEditProfileButton(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (canCreateCustomer && isCustomers) ...[
            _buildAddCustomerButton(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (isInvoices) ...[
            _buildInvoicesTopbarActions(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (canExportPayments && isPayments) ...[
            _buildPaymentsTopbarActions(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (canUseAnalytics && isAnalytics) ...[
            _buildAnalyticsTopbarActions(context, isDesktop: isDesktop),
            const SizedBox(width: 12),
          ] else if (isSettings &&
              globalController.can(AppFeature.settingsView)) ...[
            _buildSettingsTopbarActions(context, isDesktop: isDesktop),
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

  Widget _buildInvoicesTopbarActions(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final invController = Get.isRegistered<InvoicesController>()
        ? Get.find<InvoicesController>()
        : null;
    final globalController = Get.find<GlobalController>();
    final canCreateManual =
        globalController.can(AppFeature.invoicesCreateManual);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (globalController.can(AppFeature.invoicesExport))
          CustomOutlinedButton(
            text: isDesktop ? 'Export CSV' : null,
            iconData: LucideIcons.download,
            tooltip: isDesktop ? null : 'Export CSV',
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
            onPressed: () => invController?.exportCsv(),
          ),
        if (canCreateManual) ...[
          const SizedBox(width: 12),
          CustomPrimaryButton(
            text: isDesktop ? 'Create Manual Invoice' : null,
            iconData: LucideIcons.plus,
            tooltip: isDesktop ? null : 'Create Manual Invoice',
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.lightSurface,
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
            onPressed: () => invController?.createManualInvoice(),
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentsTopbarActions(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final paymentController = Get.isRegistered<PaymentController>()
        ? Get.find<PaymentController>()
        : null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomOutlinedButton(
          text: isDesktop ? 'Export CSV' : null,
          iconData: LucideIcons.download,
          tooltip: isDesktop ? null : 'Export CSV',
          height: 44,
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 12),
          onPressed: () => paymentController?.exportCsv(),
        ),
      ],
    );
  }

  Widget _buildSettingsTopbarActions(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final settingsController = Get.isRegistered<SettingsController>()
        ? Get.find<SettingsController>()
        : null;

    if (settingsController == null) return const SizedBox.shrink();

    return Obx(() {
      final hasDirty = settingsController.hasUnsavedChanges.value;

      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasDirty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warningContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'Unsaved changes',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.warningText,
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          CustomPrimaryButton(
            text: isDesktop ? 'Save changes' : null,
            iconData: isDesktop ? null : LucideIcons.save,
            tooltip: isDesktop ? null : 'Save changes',
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.lightSurface,
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 20 : 12),
            onPressed: settingsController.saveAllChanges,
          ),
        ],
      );
    });
  }

  Widget _buildAnalyticsTopbarActions(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final analyticsController = Get.isRegistered<AnalyticsController>()
        ? Get.find<AnalyticsController>()
        : null;

    if (analyticsController == null) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Obx(
          () => CustomFilterButton<String>(
            label: analyticsController.selectedRange.value,
            icon: LucideIcons.calendar,
            height: 44,
            items: analyticsController.dateRangeOptions,
            onSelected: analyticsController.onDateRange,
          ),
        ),
        const SizedBox(width: 12),
        PopupMenuButton<String>(
          tooltip: 'Export Report',
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.lightBorder),
          ),
          color: AppColors.lightSurface,
          elevation: 4,
          onSelected: (val) {
            if (val == 'csv') analyticsController.exportCsv();
            if (val == 'pdf') analyticsController.exportPdf();
          },
          itemBuilder: (context) => [
            const PopupMenuItem<String>(
              value: 'csv',
              height: 44,
              child: Text(
                'Export as CSV',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'pdf',
              height: 44,
              child: Text(
                'Export as PDF',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
          ],
          child: Container(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.download,
                  size: 16,
                  color: AppColors.lightSurface,
                ),
                if (isDesktop) ...[
                  const SizedBox(width: 8),
                  const Text(
                    'Export Report',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.lightSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditProfileButton(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomOutlinedButton(
      text: isDesktop ? 'Edit Profile' : null,
      iconData: LucideIcons.edit2,
      tooltip: isDesktop ? null : 'Edit Profile',
      iconSize: 16,
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
      onPressed: () {
        if (Get.isRegistered<CustomerDetailsController>()) {
          Get.find<CustomerDetailsController>().openEditModal();
        }
      },
    );
  }

  Widget _buildAddCustomerButton(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return CustomPrimaryButton(
      text: isDesktop ? 'Add Customer' : null,
      iconData: LucideIcons.plus,
      tooltip: isDesktop ? null : 'Add Customer',
      onPressed: () {
        if (Get.isRegistered<CustomersController>()) {
          Get.find<CustomersController>().openRegisterModal();
        }
      },
      backgroundColor: AppColors.primaryDark,
      foregroundColor: AppColors.lightSurface,
      height: 44,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 18 : 12),
    );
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
      foregroundColor: AppColors.lightSurface,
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
    final globalController = Get.find<GlobalController>();

    return Obx(() {
      final isAdmin = globalController.isAdmin;
      final initials = globalController.userInitials;
      final previewBytes = globalController.localAvatarBytes.value;
      final profileImageUrl = globalController.userProfilePictureUrl;

      return Tooltip(
        message: globalController.displayName,
        child: CustomUserAvatar(
          initials: initials,
          size: 44,
          imageUrl: previewBytes == null ? profileImageUrl : null,
          imageProvider: previewBytes != null
              ? MemoryImage(previewBytes)
              : null,
          backgroundColor: isAdmin
              ? theme.colorScheme.primary
              : AppColors.accentOrange,
          textColor: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          borderRadius: BorderRadius.circular(AppRadius.input),
          onTap: () {
            if (!Get.isRegistered<ProfileController>()) {
              Get.put(ProfileController(), permanent: true);
            }
            controller.onNavigate(Routes.profile);
          },
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Changeable Content Slot (Dashboard, Subscriptions, Customers, Invoices, etc.)
  // ---------------------------------------------------------------------------
  Widget _buildChangeableContent(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final globalController = Get.find<GlobalController>();

    return Obx(() {
      final route = controller.currentRoute.value;
      final blockedFeature = AppFeature.routeFeature[route];
      if (blockedFeature != null && !globalController.can(blockedFeature)) {
        return _buildRoleRestrictedView(
          context,
          title: 'This area is not available for your role',
          description:
              'Your account does not include this module. Use the sidebar to open a screen your role can access.',
          suggestedRoute: globalController.can(AppFeature.subscriptionsView)
              ? Routes.subscriptions
              : Routes.dashboard,
          suggestedLabel: globalController.can(AppFeature.subscriptionsView)
              ? 'Go to Subscriptions'
              : 'Go to Dashboard',
        );
      }

      switch (route) {
        case Routes.subscriptions:
          return const SubscriptionsScreen();
        case Routes.plans:
          return const PlanPricingScreen();
        case Routes.customers:
          return const CustomersScreen();
        case Routes.invoices:
          return const InvoicesScreen();
        case Routes.payments:
          return const PaymentScreen();
        case Routes.analytics:
          return const AnalyticsScreen();
        case Routes.settings:
          return const SettingsScreen();
        case Routes.profile:
          if (!Get.isRegistered<ProfileController>()) {
            Get.put(ProfileController(), permanent: true);
          }
          return const ProfileScreen();
        case Routes.dashboard:
        default:
          return const DashboardScreen();
      }
    });
  }

  Widget _buildRoleRestrictedView(
    BuildContext context, {
    required String title,
    required String description,
    required String suggestedRoute,
    required String suggestedLabel,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: CustomPrimaryCard(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.warningContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.shieldAlert,
                    size: 32,
                    color: AppColors.warningText,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppTypography.h2.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: AppTypography.r14.copyWith(
                    color: AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    CustomPrimaryButton(
                      text: suggestedLabel,
                      iconData: LucideIcons.arrowRight,
                      backgroundColor: AppColors.primaryDark,
                      foregroundColor: AppColors.lightSurface,
                      onPressed: () => controller.onNavigate(suggestedRoute),
                    ),
                    if (Get.isRegistered<GlobalController>() &&
                        Get.find<GlobalController>()
                            .can(AppFeature.dashboardView))
                      CustomOutlinedButton(
                        text: 'Go to Dashboard',
                        iconData: LucideIcons.layoutGrid,
                        onPressed: () =>
                            controller.onNavigate(Routes.dashboard),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
