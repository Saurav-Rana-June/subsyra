import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Danger zone profile settings tab (Export data & Account removal).
class DangerTabView extends GetView<ProfileController> {
  const DangerTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return CustomPrimaryCard(
      borderColor: AppColors.dangerBorder,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            'Danger zone',
            subtitle: 'These actions affect your personal account only.',
          ),
          const SizedBox(height: 16),

          // Export Personal Data
          _buildActionRow(
            title: 'Export personal data',
            subtitle:
                'Download your profile, preferences and login history as JSON.',
            action: CustomOutlinedButton(
              text: 'Export personal data',
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              onPressed: controller.exportPersonalData,
            ),
          ),
          const SizedBox(height: 16),

          // Delete Account
          _buildActionRow(
            title: 'Delete account',
            subtitle:
                'Removes your login permanently. Organization data stays with the other owners.',
            action: CustomPrimaryButton(
              text: 'Delete account',
              backgroundColor: AppColors.dangerText,
              foregroundColor: AppColors.lightSurface,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              onPressed: controller.openDeleteAccountModal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required String title,
    required String subtitle,
    required Widget action,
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
                  style: AppTypography.r13.copyWith(
                    fontWeight: FontWeight.w600,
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
          action,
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
            color: AppColors.dangerText,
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
