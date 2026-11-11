import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Security & Credentials settings tab (Password and 2FA cards displayed side-by-side).
class SecurityTabView extends GetView<ProfileController> {
  const SecurityTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildChangePasswordCard()),
          const SizedBox(width: 24),
          Expanded(child: _buildTwoFactorCard()),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildChangePasswordCard(),
        const SizedBox(height: 24),
        _buildTwoFactorCard(),
      ],
    );
  }

  Widget _buildChangePasswordCard() {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            'Change password',
            subtitle: 'Use at least 8 characters with a number and a symbol.',
          ),
          const SizedBox(height: 20),

          // Current Password
          Obx(
            () => CustomTextField(
              label: 'Current password',
              controller: controller.currentPasswordController,
              obscureText: !controller.showCurrentPassword.value,
              suffixIcon: IconButton(
                icon: Icon(
                  controller.showCurrentPassword.value
                      ? LucideIcons.eyeOff
                      : LucideIcons.eye,
                  size: 16,
                  color: AppColors.textSecondaryLight,
                ),
                onPressed: () => controller.showCurrentPassword.toggle(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // New Password
          Obx(
            () => CustomTextField(
              label: 'New password',
              controller: controller.newPasswordController,
              obscureText: !controller.showNewPassword.value,
              onChanged: (_) => controller.update(),
              suffixIcon: IconButton(
                icon: Icon(
                  controller.showNewPassword.value
                      ? LucideIcons.eyeOff
                      : LucideIcons.eye,
                  size: 16,
                  color: AppColors.textSecondaryLight,
                ),
                onPressed: () => controller.showNewPassword.toggle(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Confirm New Password
          Obx(
            () => CustomTextField(
              label: 'Confirm new password',
              controller: controller.confirmPasswordController,
              obscureText: !controller.showConfirmPassword.value,
              suffixIcon: IconButton(
                icon: Icon(
                  controller.showConfirmPassword.value
                      ? LucideIcons.eyeOff
                      : LucideIcons.eye,
                  size: 16,
                  color: AppColors.textSecondaryLight,
                ),
                onPressed: () => controller.showConfirmPassword.toggle(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Strength Indicator
          GetBuilder<ProfileController>(
            builder: (c) {
              final score = c.passwordStrengthScore;
              final color = c.passwordStrengthColor;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(4, (i) {
                      final isFilled =
                          c.newPasswordController.text.isNotEmpty &&
                          (i + 1) <= score;
                      return Expanded(
                        child: Container(
                          height: 6,
                          margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                          decoration: BoxDecoration(
                            color: isFilled ? color : AppColors.lightBorder,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Strength: ${c.passwordStrengthText}',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),

          // Password Error
          Obx(() {
            if (controller.passwordError.isNotEmpty) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: CustomInfoBanner.danger(
                  description: controller.passwordError.value,
                  showIcon: false,
                ),
              );
            }
            return const SizedBox.shrink();
          }),

          Obx(
            () => CustomPrimaryButton(
              text: 'Update password',
              isLoading: controller.isUpdatingPassword.value,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              onPressed: controller.updatePassword,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTwoFactorCard() {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            'Two-factor authentication',
            subtitle: 'Adds a second step when you sign in.',
          ),
          const SizedBox(height: 16),

          Obx(
            () => CustomSwitchField(
              title: 'Two-factor authentication (2FA)',
              subtitle: controller.twoFactorEnabled.value
                  ? 'On. Using an authenticator app.'
                  : 'Off. Your account is protected by password only.',
              value: controller.twoFactorEnabled.value,
              onChanged: controller.toggleTwoFactor,
            ),
          ),
          const SizedBox(height: 16),

          // 2FA Informational Banner
          Obx(
            () => CustomInfoBanner.info(
              description: controller.twoFactorEnabled.value
                  ? 'Your account asks for a 6-digit code from your authenticator app at sign-in.'
                  : 'Turn on 2FA to protect your account even if your password leaks.',
              showIcon: false,
            ),
          ),
          const SizedBox(height: 12),

          // Recovery codes notice
          const CustomInfoBanner.warning(
            description:
                'Store your recovery codes safely. Keep them in a password manager or printed in a secure place. Each code works once if you lose your device.',
            showIcon: false,
          ),
          const SizedBox(height: 16),

          // Recovery Codes Action Buttons
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              Obx(
                () => CustomOutlinedButton(
                  text: controller.codesOpen.value
                      ? 'Hide recovery codes'
                      : 'View recovery codes',
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  onPressed: controller.toggleRecoveryCodes,
                ),
              ),
              CustomOutlinedButton(
                text: 'Regenerate codes',
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                onPressed: controller.regenerateRecoveryCodes,
              ),
            ],
          ),

          // Render Recovery Codes Grid when open
          Obx(() {
            if (!controller.codesOpen.value) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.lightBorder),
              ),
              child: controller.recoveryCodes.isEmpty
                  ? Text(
                      controller.twoFactorEnabled.value
                          ? 'No unused recovery codes found. Click Regenerate codes to create a fresh set.'
                          : 'Enable two-factor authentication to generate one-time recovery codes.',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    )
                  : Wrap(
                      spacing: 16,
                      runSpacing: 10,
                      children: controller.recoveryCodes.map((code) {
                        return SizedBox(
                          width: 170,
                          child: Text(
                            code,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
            );
          }),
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
