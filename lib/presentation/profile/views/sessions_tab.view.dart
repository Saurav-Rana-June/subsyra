import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Active sessions & devices tab.
class SessionsTabView extends GetView<ProfileController> {
  const SessionsTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            'Active sessions & devices',
            subtitle: 'Devices currently signed in to your account.',
          ),
          const SizedBox(height: 18),

          // Sessions Table
          Obx(() {
            if (controller.isLoadingSessions.value) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: CustomListLoaderWidget(
                  rowCount: 3,
                  showFilterBar: false,
                  showFooter: false,
                  columnFlexes: [22, 20, 14, 14, 16],
                  minTableWidth: 700,
                ),
              );
            }
            if (controller.sessions.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No active device sessions found.',
                  style: AppTypography.r13.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              );
            }
            return CustomPaginatedTable(
              minTableWidth: 700,
              currentPage: 1,
              totalPages: 1,
              showFooter: false,
              columns: const [
                CustomTableColumn(label: 'Device & browser', flex: 22),
                CustomTableColumn(label: 'IP & location', flex: 20),
                CustomTableColumn(label: 'Last active', flex: 14),
                CustomTableColumn(label: 'Status', flex: 14),
                CustomTableColumn(
                  label: 'Action',
                  fixedWidth: 140,
                  headerAlignment: TextAlign.right,
                  alignment: Alignment.centerRight,
                ),
              ],
              rows: controller.sessions.map((s) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.lightBorderSubtle),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Device
                      Expanded(
                        flex: 22,
                        child: Text(
                          s.device,
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                      // Location & IP
                      Expanded(
                        flex: 20,
                        child: Text(
                          s.location,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                      // Last active
                      Expanded(
                        flex: 14,
                        child: Text(
                          s.lastActive,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                      // Status badge
                      Expanded(
                        flex: 14,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: CustomStatusBadge(
                            label: s.isCurrent ? 'Current session' : 'Active',
                            backgroundColor: s.isCurrent
                                ? AppColors.badgeDarkBackground
                                : AppColors.successContainer,
                            textColor: s.isCurrent
                                ? AppColors.badgeDarkText
                                : AppColors.successText,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                          ),
                        ),
                      ),
                      // Action
                      SizedBox(
                        width: 140,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: s.isCurrent
                              ? const SizedBox.shrink()
                              : CustomOutlinedButton(
                                  text: 'Log out device',
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  textStyle: AppTypography.r12.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  onPressed: () =>
                                      controller.logoutSession(s.id),
                                ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 20),

          CustomOutlinedButton(
            text: 'Log out all other sessions',
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            onPressed: () async {
              final confirmed = await CustomConfirmationModal
                  .confirmLogoutOtherDevices(context);
              if (confirmed == true) {
                await controller.logoutAllOtherSessions();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String title, {String? subtitle}) {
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
