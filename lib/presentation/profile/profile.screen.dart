import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/controllers/global.controller.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/profile/views/danger_tab.view.dart';
import 'package:subsyra/presentation/profile/views/general_tab.view.dart';
import 'package:subsyra/presentation/profile/views/notifications_tab.view.dart';
import 'package:subsyra/presentation/profile/views/preferences_tab.view.dart';
import 'package:subsyra/presentation/profile/views/security_tab.view.dart';
import 'package:subsyra/presentation/profile/views/sessions_tab.view.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Profile management screen for Subsyra personal user accounts.
class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 960;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 32 : 16,
            vertical: 24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Notice Banner
              _buildNoticeBanner(),

              // Profile Hero Card
              _buildHeroCard(context, isDesktop: isDesktop),
              const SizedBox(height: 24),

              // Segmented Tab Bar
              _buildTabBar(context),
              const SizedBox(height: 24),

              // Active Tab Content
              _buildActiveTabView(isDesktop: isDesktop),
              const SizedBox(height: 48),
            ],
          ),
        ),

        // Modals
        _buildDeleteAccountModal(),
        _buildTwoFactorSetupModal(),
        _buildTwoFactorDisableModal(),
        _buildVerifyEmailModal(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Notice Banner
  // ---------------------------------------------------------------------------
  Widget _buildNoticeBanner() {
    return Obx(() {
      final message = controller.noticeMessage.value;
      if (message == null || message.isEmpty) return const SizedBox.shrink();

      final isSuccess = controller.isNoticeSuccess.value;

      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: isSuccess
            ? CustomInfoBanner.success(
                description: message,
                action: IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  color: AppColors.successText,
                  splashRadius: 18,
                  onPressed: controller.dismissNotice,
                ),
              )
            : CustomInfoBanner.info(
                description: message,
                action: IconButton(
                  icon: const Icon(LucideIcons.x, size: 16),
                  color: AppColors.infoText,
                  splashRadius: 18,
                  onPressed: controller.dismissNotice,
                ),
              ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Profile Hero Card
  // ---------------------------------------------------------------------------
  Widget _buildHeroCard(BuildContext context, {required bool isDesktop}) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Obx(() {
        final emailVerified =
            controller.isEmailVerified.value && !controller.emailChanged;
        final isTfaOn = controller.twoFactorEnabled.value;
        final hasDirty = controller.isDirty.value;

        return Wrap(
          spacing: 24,
          runSpacing: 20,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.spaceBetween,
          children: [
            // Left: Avatar + Identity Info
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar with Camera Badge
                CustomUserAvatar(
                  initials: controller.initials,
                  imageUrl: controller.profilePictureUrl.value,
                  size: 80,
                  borderRadius: BorderRadius.circular(24),
                  backgroundColor: controller.avatarBgColor,
                  textColor: controller.avatarFgColor,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  showBadge: true,
                  badgeAlignment: Alignment.bottomRight,
                  badgeOffset: const Offset(6, 6),
                  badgeWidget: InkWell(
                    onTap: controller.changeAvatar,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.primaryDark,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.lightSurface,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.camera,
                        size: 14,
                        color: AppColors.lightSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),

                // Name, Email, Badges
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.fullName,
                        style: AppTypography.h2.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${controller.jobTitleController.text} · ${controller.emailController.text}',
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Status Pills & Avatar Text Buttons
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CustomStatusBadge(
                            label: currentRole.value.toUpperCase(),
                            backgroundColor:
                                (Get.isRegistered<GlobalController>() &&
                                        GlobalController.to.isCustomer)
                                    ? AppColors.accentOrange
                                    : AppColors.badgeDarkBackground,
                            textColor: (Get.isRegistered<GlobalController>() &&
                                    GlobalController.to.isCustomer)
                                ? Colors.white
                                : AppColors.badgeDarkText,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                          ),
                          CustomStatusBadge(
                            label: emailVerified
                                ? 'Verified email'
                                : 'Unverified',
                            backgroundColor: emailVerified
                                ? AppColors.successContainer
                                : AppColors.warningContainer,
                            textColor: emailVerified
                                ? AppColors.successText
                                : AppColors.warningText,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                          ),
                          CustomStatusBadge(
                            label: isTfaOn ? '2FA on' : '2FA off',
                            backgroundColor: isTfaOn
                                ? AppColors.infoContainer
                                : AppColors.dangerContainer,
                            textColor: isTfaOn
                                ? AppColors.infoText
                                : AppColors.dangerText,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                          ),
                          CustomTextButton(
                            text: 'Change avatar',
                            foregroundColor: AppColors.accentOrangeDark,
                            height: 28,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            onPressed: controller.changeAvatar,
                          ),
                          CustomTextButton(
                            text: 'Remove photo',
                            foregroundColor: AppColors.textSecondaryLight,
                            height: 28,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            onPressed: controller.removeAvatar,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Right: Discard, Save changes, Sign out
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasDirty) ...[
                  const CustomStatusBadge(
                    label: 'Unsaved changes',
                    backgroundColor: AppColors.warningContainer,
                    textColor: AppColors.warningText,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                  const SizedBox(width: 10),
                ],
                CustomOutlinedButton(
                  text: 'Discard',
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  onPressed: controller.discardAllChanges,
                ),
                const SizedBox(width: 10),
                CustomPrimaryButton(
                  text: 'Save changes',
                  isLoading: controller.isSavingProfile.value,
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.lightSurface,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  onPressed: controller.saveAllChanges,
                ),
                const SizedBox(width: 10),
                CustomOutlinedButton(
                  text: 'Sign out',
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  onPressed: () async {
                    final confirmed =
                        await CustomConfirmationModal.confirmSignOut(context);
                    if (confirmed == true) {
                      controller.signOut();
                    }
                  },
                ),
              ],
            ),
          ],
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // Segmented Tab Bar
  // ---------------------------------------------------------------------------
  Widget _buildTabBar(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Obx(
        () => CustomSegmentTab<String>(
          selectedValue: controller.selectedTab.value,
          onTabSelected: controller.selectTab,
          isScrollable: true,
          height: 44,
          padding: const EdgeInsets.all(4),
          itemPadding: const EdgeInsets.symmetric(horizontal: 16),
          backgroundColor: AppColors.lightInputBackground,
          items: const [
            CustomSegmentTabItem<String>(value: 'general', label: 'General'),
            CustomSegmentTabItem<String>(
              value: 'security',
              label: 'Security & credentials',
            ),
            CustomSegmentTabItem<String>(value: 'prefs', label: 'Preferences'),
            CustomSegmentTabItem<String>(
              value: 'notif',
              label: 'Notifications',
            ),
            CustomSegmentTabItem<String>(
              value: 'sessions',
              label: 'Sessions & devices',
            ),
            CustomSegmentTabItem<String>(
              value: 'danger',
              label: 'Danger zone',
              selectedForegroundColor: AppColors.dangerText,
              unselectedForegroundColor: AppColors.dangerText,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tab View Switcher
  // ---------------------------------------------------------------------------
  Widget _buildActiveTabView({required bool isDesktop}) {
    return Obx(() {
      switch (controller.selectedTab.value) {
        case 'security':
          return SecurityTabView(isDesktop: isDesktop);
        case 'prefs':
          return PreferencesTabView(isDesktop: isDesktop);
        case 'notif':
          return NotificationsTabView(isDesktop: isDesktop);
        case 'sessions':
          return SessionsTabView(isDesktop: isDesktop);
        case 'danger':
          return DangerTabView(isDesktop: isDesktop);
        case 'general':
        default:
          return GeneralTabView(isDesktop: isDesktop);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Delete Account Modal Dialog
  // ---------------------------------------------------------------------------
  Widget _buildDeleteAccountModal() {
    return Obx(() {
      if (!controller.isDeleteModalOpen.value) {
        return const SizedBox.shrink();
      }

      return CustomModalWidget(
        title: 'Delete your account?',
        subtitle:
            'This permanently removes your login and personal data. You cannot undo this. Enter your password to confirm.',
        maxWidth: 460,
        onClose: controller.closeDeleteAccountModal,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              label: 'Password',
              controller: controller.deletePasswordController,
              obscureText: true,
            ),
            Obx(() {
              if (controller.deletePasswordError.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    controller.deletePasswordError.value,
                    style: AppTypography.r12.copyWith(
                      color: AppColors.dangerText,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
        footer: Row(
          children: [
            Expanded(
              child: CustomOutlinedButton(
                text: 'Cancel',
                height: 44,
                onPressed: controller.closeDeleteAccountModal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomPrimaryButton(
                text: 'Delete account',
                isLoading: controller.isDeletingAccount.value,
                backgroundColor: AppColors.dangerText,
                foregroundColor: AppColors.lightSurface,
                height: 44,
                onPressed: controller.confirmDeleteAccount,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTwoFactorSetupModal() {
    return Obx(() {
      if (!controller.isTwoFactorSetupOpen.value) {
        return const SizedBox.shrink();
      }

      return CustomModalWidget(
        title: 'Set up two-factor authentication',
        subtitle:
            'Add the secret key below to your authenticator app, then enter the 6-digit code to enable 2FA.',
        maxWidth: 460,
        onClose: controller.closeTwoFactorModals,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (controller.pendingTwoFactorSecret.isNotEmpty) ...[
              Text(
                'Authenticator secret key',
                style: AppTypography.r12.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightBorder),
                ),
                child: SelectableText(
                  controller.pendingTwoFactorSecret.value,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            CustomTextField(
              label: '6-digit verification code',
              hintText: 'e.g. 123456',
              controller: controller.twoFactorCodeController,
              keyboardType: TextInputType.number,
            ),
            if (controller.twoFactorModalError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.twoFactorModalError.value,
                  style: AppTypography.r12.copyWith(color: AppColors.dangerText),
                ),
              ),
          ],
        ),
        footer: Row(
          children: [
            Expanded(
              child: CustomOutlinedButton(
                text: 'Cancel',
                height: 44,
                onPressed: controller.closeTwoFactorModals,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomPrimaryButton(
                text: 'Verify & enable',
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.lightSurface,
                height: 44,
                onPressed: controller.confirmEnableTwoFactor,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTwoFactorDisableModal() {
    return Obx(() {
      if (!controller.isTwoFactorDisableOpen.value) {
        return const SizedBox.shrink();
      }

      return CustomModalWidget(
        title: 'Disable two-factor authentication?',
        subtitle:
            'Your account will rely on your password only. Enter your current password to confirm.',
        maxWidth: 440,
        onClose: controller.closeTwoFactorModals,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              label: 'Current password',
              controller: controller.twoFactorDisablePasswordController,
              obscureText: true,
            ),
            if (controller.twoFactorModalError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.twoFactorModalError.value,
                  style: AppTypography.r12.copyWith(color: AppColors.dangerText),
                ),
              ),
          ],
        ),
        footer: Row(
          children: [
            Expanded(
              child: CustomOutlinedButton(
                text: 'Cancel',
                height: 44,
                onPressed: controller.closeTwoFactorModals,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomPrimaryButton(
                text: 'Disable 2FA',
                backgroundColor: AppColors.dangerText,
                foregroundColor: AppColors.lightSurface,
                height: 44,
                onPressed: controller.confirmDisableTwoFactor,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildVerifyEmailModal() {
    return Obx(() {
      if (!controller.isVerifyEmailModalOpen.value) {
        return const SizedBox.shrink();
      }

      return CustomModalWidget(
        title: 'Verify work email',
        subtitle:
            'Enter the verification token sent to ${controller.emailController.text.trim()}.',
        maxWidth: 440,
        onClose: controller.closeVerifyEmailModal,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              label: 'Verification token',
              controller: controller.emailVerifyTokenController,
            ),
            if (controller.emailVerifyError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.emailVerifyError.value,
                  style: AppTypography.r12.copyWith(color: AppColors.dangerText),
                ),
              ),
          ],
        ),
        footer: Row(
          children: [
            Expanded(
              child: CustomOutlinedButton(
                text: 'Cancel',
                height: 44,
                onPressed: controller.closeVerifyEmailModal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomPrimaryButton(
                text: 'Verify email',
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.lightSurface,
                height: 44,
                onPressed: controller.confirmEmailVerification,
              ),
            ),
          ],
        ),
      );
    });
  }
}
