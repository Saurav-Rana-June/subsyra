import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:scenario_kit_flutter/scenario_kit_flutter.dart';
import 'package:subsyra/infrastructure/scenario/subsyra_scenario_kit.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/settings/views/billing_tab.view.dart';
import 'package:subsyra/presentation/settings/views/developers_tab.view.dart';
import 'package:subsyra/presentation/settings/views/gateways_tab.view.dart';
import 'package:subsyra/presentation/settings/views/notifications_tab.view.dart';
import 'package:subsyra/presentation/settings/views/organization_tab.view.dart';
import 'package:subsyra/presentation/settings/views/security_tab.view.dart';
import 'package:subsyra/presentation/settings/views/tax_tab.view.dart';
import 'package:subsyra/presentation/settings/views/team_tab.view.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Full-featured multi-tab Settings screen for Subsyra.
class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key, this.showStandaloneHeader = false});

  final bool showStandaloneHeader;

  @override
  Widget build(BuildContext context) {
    return SubsyraScenarioKit(
      scenarios: [
        Scenario.success(
          name: 'Organization Profile (Default)',
          group: 'Settings',
          isDefault: true,
          description: 'Company information, branding colors, and contact address tab',
          metadata: const {'tab': 'organization'},
          builder: (context) => _buildScaffold(context, forceTab: SettingsTab.org),
        ),
        Scenario(
          name: 'Gateways & Razorpay Setup',
          group: 'Settings',
          description: 'Payment gateway API credentials, test mode toggle, and webhook configuration',
          metadata: const {'tab': 'gateways'},
          builder: (context) => _buildScaffold(context, forceTab: SettingsTab.gateways),
        ),
        Scenario(
          name: 'Billing & Invoicing Rules',
          group: 'Settings',
          description: 'Billing cycle intervals, dunning grace period, and invoice numbering',
          metadata: const {'tab': 'billing'},
          builder: (context) => _buildScaffold(context, forceTab: SettingsTab.billing),
        ),
        Scenario(
          name: 'Security & 2FA Rules',
          group: 'Settings',
          description: 'Two-factor enforcement, session timeouts, and password complexity',
          metadata: const {'tab': 'security'},
          builder: (context) => _buildScaffold(context, forceTab: SettingsTab.security),
        ),
        Scenario(
          name: 'Team & RBAC Matrix',
          group: 'Settings',
          description: 'Operator directory and granular role-based access entitlements',
          metadata: const {'tab': 'team'},
          builder: (context) => _buildScaffold(context, forceTab: SettingsTab.team),
        ),
        Scenario(
          name: 'Invite Member Modal',
          group: 'Settings',
          description: 'Modal dialog to invite new platform administrators with role selector',
          metadata: const {'modal': 'invite_member'},
          builder: (context) => _buildScaffold(context, forceInviteModal: true),
        ),
      ],
    );
  }

  Widget _buildScaffold(
    BuildContext context, {
    SettingsTab? forceTab,
    bool forceInviteModal = false,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 960;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 16,
              vertical: isDesktop ? 24 : 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showStandaloneHeader) ...[
                  _buildStandaloneHeader(context, isDesktop: isDesktop),
                  const SizedBox(height: 24),
                ],

                // Responsive Layout: Side Tabs + Main Content Panel
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isStacked = constraints.maxWidth < 900;
                    if (isStacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTabsNavigation(
                            context,
                            isHorizontal: true,
                            forceTab: forceTab,
                          ),
                          const SizedBox(height: 20),
                          _buildActiveTabContent(
                            context,
                            isDesktop: isDesktop,
                            forceTab: forceTab,
                          ),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 260,
                          child: _buildTabsNavigation(
                            context,
                            isHorizontal: false,
                            forceTab: forceTab,
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: _buildActiveTabContent(
                            context,
                            isDesktop: isDesktop,
                            forceTab: forceTab,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Slide-Over Webhook Delivery Logs Drawer
          Obx(() {
            final logIdx = controller.selectedEndpointLogIndex.value;
            if (logIdx == null) return const SizedBox.shrink();
            return _buildWebhookLogsDrawer(context, logIdx);
          }),

          // Modals
          if (forceInviteModal)
            _buildInviteMemberModal(context)
          else
            Obx(() {
              if (controller.isInviteModalOpen.value) {
                return _buildInviteMemberModal(context);
              }
              if (controller.isCreateKeyModalOpen.value) {
                return _buildCreateApiKeyModal(context);
              }
              if (controller.dangerModalAction.value != null) {
                return _buildDangerConfirmationModal(context);
              }
              return const SizedBox.shrink();
            }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Topbar / Standalone Header
  // ---------------------------------------------------------------------------
  Widget _buildStandaloneHeader(
    BuildContext context, {
    required bool isDesktop,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Settings',
              style: AppTypography.h2.copyWith(
                fontSize: AppScale.font(isDesktop ? 26 : 22),
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Billing configurations, tax rules & team access',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() {
              if (!controller.hasUnsavedChanges.value) {
                return const SizedBox.shrink();
              }
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: const CustomStatusBadge(
                  label: 'Unsaved changes',
                  backgroundColor: AppColors.warningContainer,
                  textColor: AppColors.warningText,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  fontSize: 11,
                ),
              );
            }),
            CustomPrimaryButton(
              text: 'Save changes',
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              onPressed: controller.saveAllChanges,
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Side Tabs Navigation (With Icons)
  // ---------------------------------------------------------------------------
  Widget _buildTabsNavigation(
    BuildContext context, {
    required bool isHorizontal,
    SettingsTab? forceTab,
  }) {
    if (forceTab != null) {
      final current = forceTab;

      if (isHorizontal) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: SettingsTab.values.map((tab) {
              final isSelected = current == tab;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => controller.onTab(tab),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.lightInputBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          tab.icon,
                          size: 16,
                          color: isSelected
                              ? AppColors.lightSurface
                              : AppColors.textPrimaryLight,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tab.title,
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.lightSurface
                                : AppColors.textPrimaryLight,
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
      }

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          border: Border.all(color: AppColors.lightBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: SettingsTab.values.map((tab) {
            final isSelected = current == tab;
            return InkWell(
              onTap: () => controller.onTab(tab),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryDark
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        tab.icon,
                        size: 16,
                        color: isSelected
                            ? AppColors.lightSurface
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tab.title,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? AppColors.lightSurface
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tab.subtitle,
                            style: AppTypography.r12.copyWith(
                              color: isSelected
                                  ? AppColors.lightSurface.withValues(
                                      alpha: 0.8,
                                    )
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    }

    return Obx(() {
      final current = controller.activeTab.value;

      if (isHorizontal) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: SettingsTab.values.map((tab) {
              final isSelected = current == tab;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => controller.onTab(tab),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.lightInputBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          tab.icon,
                          size: 16,
                          color: isSelected
                              ? AppColors.lightSurface
                              : AppColors.textPrimaryLight,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tab.title,
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.lightSurface
                                : AppColors.textPrimaryLight,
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
      }

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          border: Border.all(color: AppColors.lightBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: SettingsTab.values.map((tab) {
            final isSelected = current == tab;
            return InkWell(
              onTap: () => controller.onTab(tab),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryDark
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        tab.icon,
                        size: 16,
                        color: isSelected
                            ? AppColors.lightSurface
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tab.title,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? AppColors.lightSurface
                                  : AppColors.textPrimaryLight,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tab.subtitle,
                            style: AppTypography.r12.copyWith(
                              fontSize: 11,
                              color: isSelected
                                  ? AppColors.lightSurface.withValues(
                                      alpha: 0.75,
                                    )
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Active Tab Content Switcher
  // ---------------------------------------------------------------------------
  Widget _buildActiveTabContent(
    BuildContext context, {
    required bool isDesktop,
    SettingsTab? forceTab,
  }) {
    if (forceTab != null) {
      switch (forceTab) {
        case SettingsTab.org:
          return OrganizationTabView(isDesktop: isDesktop);
        case SettingsTab.billing:
          return BillingTabView(isDesktop: isDesktop);
        case SettingsTab.gateways:
          return GatewaysTabView(isDesktop: isDesktop);
        case SettingsTab.tax:
          return TaxTabView(isDesktop: isDesktop);
        case SettingsTab.notif:
          return NotificationsTabView(isDesktop: isDesktop);
        case SettingsTab.team:
          return TeamTabView(isDesktop: isDesktop);
        case SettingsTab.dev:
          return DevelopersTabView(isDesktop: isDesktop);
        case SettingsTab.security:
          return SecurityTabView(isDesktop: isDesktop);
      }
    }

    return Obx(() {
      final tab = controller.activeTab.value;
      switch (tab) {
        case SettingsTab.org:
          return OrganizationTabView(isDesktop: isDesktop);
        case SettingsTab.billing:
          return BillingTabView(isDesktop: isDesktop);
        case SettingsTab.gateways:
          return GatewaysTabView(isDesktop: isDesktop);
        case SettingsTab.tax:
          return TaxTabView(isDesktop: isDesktop);
        case SettingsTab.notif:
          return NotificationsTabView(isDesktop: isDesktop);
        case SettingsTab.team:
          return TeamTabView(isDesktop: isDesktop);
        case SettingsTab.dev:
          return DevelopersTabView(isDesktop: isDesktop);
        case SettingsTab.security:
          return SecurityTabView(isDesktop: isDesktop);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Slide-over Webhook Delivery Logs Drawer
  // ---------------------------------------------------------------------------
  Widget _buildWebhookLogsDrawer(BuildContext context, int endpointIndex) {
    final ep = controller.webhookEndpoints[endpointIndex];
    final logs = controller.endpointLogs[endpointIndex];

    return Positioned.fill(
      child: GestureDetector(
        onTap: controller.closeLogsDrawer,
        child: Container(
          color: AppColors.primaryDark.withValues(alpha: 0.45),
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {}, // prevent dismissing when tapping inside
            child: Container(
              width: 520,
              height: double.infinity,
              color: AppColors.lightSurface,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Delivery logs',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                ep.url,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: controller.closeLogsDrawer,
                          icon: const Icon(LucideIcons.x, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Log entries list
                    Column(
                      children: logs.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final log = entry.value;
                        final isSelected =
                            controller.selectedLogItemIndex.value == idx;

                        return InkWell(
                          onTap: () =>
                              controller.selectedLogItemIndex.value = idx,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.lightInputBackground
                                  : Colors.transparent,
                              border: const Border(
                                bottom: BorderSide(
                                  color: AppColors.lightBorderSubtle,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      log.event,
                                      style: AppTypography.r13.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    Text(
                                      log.time,
                                      style: AppTypography.r12.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                                CustomStatusBadge(
                                  label: log.code,
                                  backgroundColor: log.isSuccess
                                      ? AppColors.successContainer
                                      : AppColors.dangerContainer,
                                  textColor: log.isSuccess
                                      ? AppColors.successText
                                      : AppColors.dangerText,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),

                    // Payload Display
                    const Text(
                      'Request payload',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        controller.currentLogPayload,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          height: 1.6,
                          color: AppColors.lightBorder,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    RichText(
                      text: TextSpan(
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                        children: [
                          const TextSpan(text: 'Response: '),
                          TextSpan(
                            text: controller.currentLogResponse,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ],
                      ),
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

  // ---------------------------------------------------------------------------
  // Modals (Invite, Create Key, Danger Confirm)
  // ---------------------------------------------------------------------------
  Widget _buildInviteMemberModal(BuildContext context) {
    return CustomModalWidget(
      maxWidth: 440,
      title: 'Invite team member',
      onClose: controller.closeInviteModal,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: 'Email',
            controller: controller.inviteEmailController,
            hintText: 'name@company.example',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          Obx(
            () => CustomDropdownField<String>(
              label: 'Role',
              value: controller.inviteSelectedRole.value,
              items: controller.roleOptions
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (val) {
                if (val != null) controller.inviteSelectedRole.value = val;
              },
            ),
          ),
          Obx(() {
            if (controller.inviteError.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                controller.inviteError.value,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.dangerText,
                ),
              ),
            );
          }),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: CustomOutlinedButton(
              text: 'Cancel',
              onPressed: controller.closeInviteModal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomPrimaryButton(
              text: 'Send invite',
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              onPressed: controller.sendTeamInvite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateApiKeyModal(BuildContext context) {
    return CustomModalWidget(
      maxWidth: 440,
      title: 'Create API key',
      onClose: controller.closeCreateKeyModal,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: 'Key name',
            controller: controller.newKeyNameController,
            hintText: 'e.g. Staging server',
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Type',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => CustomSegmentTab.fromStrings(
                  tabs: const ['Secret', 'Publishable'],
                  selectedTab: controller.newKeyType.value,
                  onTabSelected: (val) => controller.newKeyType.value = val,
                  height: 40,
                  backgroundColor: AppColors.lightInputBackground,
                  selectedBackgroundColor: AppColors.primaryDark,
                  unselectedBackgroundColor: Colors.transparent,
                  selectedForegroundColor: AppColors.lightSurface,
                  unselectedForegroundColor: AppColors.textPrimaryLight,
                  borderRadius: BorderRadius.circular(12),
                  tabBorderRadius: BorderRadius.circular(9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Obx(
            () => CustomDropdownField<String>(
              label: 'Permission scope',
              value: controller.newKeyScope.value,
              items: const [
                DropdownMenuItem(
                  value: 'Full access',
                  child: Text('Full access'),
                ),
                DropdownMenuItem(value: 'Read-only', child: Text('Read-only')),
                DropdownMenuItem(
                  value: 'Checkout only',
                  child: Text('Checkout only'),
                ),
              ],
              onChanged: (val) {
                if (val != null) controller.newKeyScope.value = val;
              },
            ),
          ),
          Obx(() {
            if (controller.keyModalError.value.isEmpty) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                controller.keyModalError.value,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.dangerText,
                ),
              ),
            );
          }),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: CustomOutlinedButton(
              text: 'Cancel',
              onPressed: controller.closeCreateKeyModal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomPrimaryButton(
              text: 'Create key',
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              onPressed: controller.createApiKey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDangerConfirmationModal(BuildContext context) {
    final isClose = controller.dangerModalAction.value == 'close';

    return CustomModalWidget(
      maxWidth: 460,
      title: isClose ? 'Close organization account?' : 'Transfer ownership?',
      onClose: controller.closeDangerModal,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isClose
                ? 'Billing is deactivated and every team member loses access. Export your data first if you need a backup.'
                : 'The new owner gets full control, and you become an Admin. They must accept by email.',
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          if (isClose) ...[
            CustomTextField(
              label: 'Type CLOSE to confirm',
              controller: controller.dangerConfirmInputController,
              hintText: 'CLOSE',
            ),
            Obx(() {
              if (controller.dangerConfirmError.value.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.dangerConfirmError.value,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.dangerText,
                  ),
                ),
              );
            }),
          ] else ...[
            Obx(
              () => CustomDropdownField<String>(
                label: 'New owner',
                value: controller.transferTarget.value,
                items: const [
                  DropdownMenuItem(
                    value: 'Riya Sen',
                    child: Text('Riya Sen · Admin'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) controller.transferTarget.value = val;
                },
              ),
            ),
          ],
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: CustomOutlinedButton(
              text: 'Cancel',
              onPressed: controller.closeDangerModal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomPrimaryButton(
              text: isClose ? 'Close account' : 'Transfer ownership',
              backgroundColor: AppColors.dangerText,
              foregroundColor: AppColors.lightSurface,
              onPressed: controller.confirmDangerAction,
            ),
          ),
        ],
      ),
    );
  }
}
