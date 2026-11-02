import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Team & Access (RBAC) settings view.
class TeamTabView extends GetView<SettingsController> {
  const TeamTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Team Members Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'Team members',
                    subtitle: 'People with access to this workspace.',
                  ),
                  CustomPrimaryButton(
                    text: '+ Invite member',
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: AppColors.lightSurface,
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    onPressed: controller.openInviteModal,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Members Table
              Obx(
                () => CustomPaginatedTable(
                  minTableWidth: 700,
                  currentPage: 1,
                  totalPages: 1,
                  showFooter: false,
                  columns: const [
                    CustomTableColumn(label: 'Member', flex: 22),
                    CustomTableColumn(label: 'Role', flex: 13),
                    CustomTableColumn(label: 'Status', flex: 10),
                    CustomTableColumn(
                      label: 'Actions',
                      fixedWidth: 165,
                      headerAlignment: TextAlign.right,
                      alignment: Alignment.centerRight,
                    ),
                  ],
                  rows: controller.teamMembers.map((m) {
                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.lightBorderSubtle,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 22,
                            child: Row(
                              children: [
                                CustomUserAvatar(
                                  name: m.name,
                                  size: 36,
                                  borderRadius: BorderRadius.circular(10),
                                  backgroundColor:
                                      AppColors.lightInputBackground,
                                  textStyle: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: AppTypography.r13.copyWith(
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimaryLight,
                                        ),
                                      ),
                                      Text(
                                        m.email,
                                        style: AppTypography.r12.copyWith(
                                          color: AppColors.textSecondaryLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 13,
                            child: Text(
                              m.role,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 10,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: CustomStatusBadge(
                                label: m.status,
                                backgroundColor: m.isActive
                                    ? AppColors.successContainer
                                    : AppColors.warningContainer,
                                textColor: m.isActive
                                    ? AppColors.successText
                                    : AppColors.warningText,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 165,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (!m.isActive) ...[
                                  CustomOutlinedButton(
                                    text: 'Resend',
                                    height: 32,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    onPressed: () => controller.resendInvite(m),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                if (m.role != 'Owner')
                                  CustomTextButton(
                                    text: 'Remove',
                                    foregroundColor: AppColors.dangerText,
                                    height: 32,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    onPressed: () => controller.removeMember(m),
                                  ),
                              ],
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

        // Permission Matrix Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Permission matrix',
                subtitle: 'What each role can do. Owner permissions are fixed.',
              ),
              const SizedBox(height: 18),
              // Permission Matrix Table
              Obx(
                () => CustomPaginatedTable(
                  minTableWidth: 580,
                  currentPage: 1,
                  totalPages: 1,
                  showFooter: false,
                  columns: const [
                    CustomTableColumn(label: 'Permission', flex: 24),
                    CustomTableColumn(
                      label: 'Owner',
                      flex: 10,
                      headerAlignment: TextAlign.center,
                      alignment: Alignment.center,
                    ),
                    CustomTableColumn(
                      label: 'Admin',
                      flex: 10,
                      headerAlignment: TextAlign.center,
                      alignment: Alignment.center,
                    ),
                    CustomTableColumn(
                      label: 'Billing Manager',
                      flex: 13,
                      headerAlignment: TextAlign.center,
                      alignment: Alignment.center,
                    ),
                    CustomTableColumn(
                      label: 'Support / Read-only',
                      flex: 13,
                      headerAlignment: TextAlign.center,
                      alignment: Alignment.center,
                    ),
                  ],
                  rows: controller.permissionLabels.asMap().entries.map((e) {
                    final pIdx = e.key;
                    final label = e.value;
                    final rowStates = controller.permissionsMatrix[pIdx];

                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.lightBorderSubtle,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 24,
                            child: Text(
                              label,
                              style: AppTypography.r13.copyWith(
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          // 4 Role Toggle Switches
                          ...[0, 1, 2, 3].map((rIdx) {
                            final isChecked = rowStates[rIdx];
                            final isOwner = rIdx == 0;
                            final flexVal = rIdx < 2 ? 10 : 13;

                            return Expanded(
                              flex: flexVal,
                              child: Center(
                                child: CustomSwitchField(
                                  value: isChecked,
                                  enabled: !isOwner,
                                  showDivider: false,
                                  padding: EdgeInsets.zero,
                                  activeTrackColor: isOwner
                                      ? AppColors.textSecondaryLight
                                      : AppColors.primaryDark,
                                  onChanged: isOwner
                                      ? null
                                      : (_) => controller.togglePermission(
                                          pIdx,
                                          rIdx,
                                        ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    );
                  }).toList(),
                ),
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
}
