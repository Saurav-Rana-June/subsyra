import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Security & Danger Zone settings view.
class SecurityTabView extends GetView<SettingsController> {
  const SecurityTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Two-Factor Authentication Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Two-factor authentication'),
              const SizedBox(height: 10),
              Obx(
                () => CustomSwitchField(
                  title: 'Require 2FA for all team members',
                  subtitle:
                      'Members without 2FA are prompted to set it up at next sign-in.',
                  value: controller.enforce2fa.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.enforce2fa.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              const SizedBox(height: 10),
              Obx(
                () => Text(
                  controller.enforce2fa.value
                      ? 'Enforced. All active members must use two-factor authentication.'
                      : 'Not enforced. 3 of 4 active members have 2FA turned on.',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Active Sessions Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'Active sessions',
                    subtitle: 'Browsers and devices signed in to your account.',
                  ),
                  CustomOutlinedButton(
                    text: 'Log out all other sessions',
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    onPressed: () async {
                      final confirmed = await CustomConfirmationModal
                          .confirmLogoutOtherDevices(context);
                      if (confirmed == true) {
                        controller.logoutOtherSessions();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Obx(
                () => Column(
                  children: controller.deviceSessions.map((session) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.lightBorderSubtle,
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.device,
                                style: AppTypography.r13.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimaryLight,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${session.where} · ${session.last}',
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textSecondaryLight,
                                ),
                              ),
                            ],
                          ),
                          if (session.current)
                            const CustomStatusBadge(
                              label: 'This device',
                              backgroundColor: AppColors.successContainer,
                              textColor: AppColors.successText,
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Audit Logs Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'Audit logs',
                    subtitle: 'Security trail of sensitive actions.',
                  ),
                  CustomOutlinedButton(
                    text: 'Download CSV',
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: controller.downloadAuditCsv,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // Audit Logs Table
              CustomPaginatedTable(
                minTableWidth: 620,
                currentPage: 1,
                totalPages: 1,
                showFooter: false,
                columns: const [
                  CustomTableColumn(label: 'Time', flex: 12),
                  CustomTableColumn(label: 'Actor', flex: 12),
                  CustomTableColumn(label: 'Action', flex: 16),
                  CustomTableColumn(label: 'Detail', flex: 20),
                ],
                rows: controller.auditLogs.map((l) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.lightBorderSubtle),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 12,
                          child: Text(
                            l.time,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 12,
                          child: Text(
                            l.actor,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 16,
                          child: Text(
                            l.action,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 20,
                          child: Text(
                            l.detail,
                            style: AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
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
        ),
        const SizedBox(height: 24),

        // Danger Zone Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          borderColor: AppColors.dangerBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Danger zone',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dangerText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'These actions affect your whole organization.',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 16),
              _buildDangerRow(
                title: 'Export all organization data',
                subtitle: 'Download a full JSON or CSV backup.',
                ctaText: 'Export data',
                isDestructive: false,
                onPressed: controller.exportOrganizationData,
              ),
              _buildDangerRow(
                title: 'Transfer ownership',
                subtitle: 'Hand the Owner role to another admin.',
                ctaText: 'Transfer…',
                isDestructive: false,
                onPressed: () => controller.openDangerModal('transfer'),
              ),
              _buildDangerRow(
                title: 'Close organization account',
                subtitle:
                    'Deactivates billing and removes access for everyone.',
                ctaText: 'Close account…',
                isDestructive: true,
                onPressed: () => controller.openDangerModal('close'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.h3.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimaryLight,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDangerRow({
    required String title,
    required String subtitle,
    required String ctaText,
    required bool isDestructive,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.lightBorderSubtle)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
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
                  subtitle,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (isDestructive)
            CustomPrimaryButton(
              text: ctaText,
              backgroundColor: AppColors.dangerText,
              foregroundColor: AppColors.lightSurface,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              onPressed: onPressed,
            )
          else
            CustomOutlinedButton(
              text: ctaText,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              onPressed: onPressed,
            ),
        ],
      ),
    );
  }
}
