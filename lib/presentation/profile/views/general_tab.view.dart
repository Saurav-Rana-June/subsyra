import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// General profile settings tab (Personal information & contacts).
class GeneralTabView extends GetView<ProfileController> {
  const GeneralTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            'Personal information',
            subtitle: 'Your name and contact details shown to teammates.',
          ),
          const SizedBox(height: 20),

          // First Name & Last Name
          if (isDesktop)
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'First name',
                    controller: controller.firstNameController,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Last name',
                    controller: controller.lastNameController,
                  ),
                ),
              ],
            )
          else ...[
            CustomTextField(
              label: 'First name',
              controller: controller.firstNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Last name',
              controller: controller.lastNameController,
            ),
          ],
          const SizedBox(height: 16),

          // Display Name & Job Title
          if (isDesktop)
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Display name / public handle',
                    controller: controller.displayNameController,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Job title',
                    hintText: 'e.g. Head of Finance',
                    controller: controller.jobTitleController,
                  ),
                ),
              ],
            )
          else ...[
            CustomTextField(
              label: 'Display name / public handle',
              controller: controller.displayNameController,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Job title',
              hintText: 'e.g. Head of Finance',
              controller: controller.jobTitleController,
            ),
          ],
          const SizedBox(height: 16),

          // Work Email & Phone Number
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildEmailField()),
                const SizedBox(width: 16),
                Expanded(child: _buildPhoneField()),
              ],
            )
          else ...[
            _buildEmailField(),
            const SizedBox(height: 16),
            _buildPhoneField(),
          ],

          // Email Changed / Unverified Notice Banner
          Obx(() {
            if (controller.emailChanged) {
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: CustomInfoBanner.warning(
                  description:
                      'Changing your work email requires verification. We will send a link to the new address when you save.',
                  showIcon: false,
                ),
              );
            }
            if (!controller.isEmailVerified.value) {
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: CustomInfoBanner.warning(
                  description:
                      'Your current work email address is unverified. Request a verification link or enter your token.',
                  showIcon: false,
                  action: Wrap(
                    spacing: 8,
                    children: [
                      CustomTextButton(
                        text: 'Resend link',
                        foregroundColor: AppColors.warningText,
                        height: 30,
                        onPressed: controller.resendEmailVerification,
                      ),
                      CustomTextButton(
                        text: 'Enter token',
                        foregroundColor: AppColors.primaryDark,
                        height: 30,
                        onPressed: controller.openVerifyEmailModal,
                      ),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          const SizedBox(height: 20),
          _buildSectionActions(
            dirty: controller.isGeneralDirty,
            saving: controller.isSavingProfile,
            onSave: controller.saveGeneral,
            onDiscard: controller.discardGeneral,
          ),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return Obx(() {
      final isVerified =
          controller.isEmailVerified.value && !controller.emailChanged;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            label: 'Work email',
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Align(
                alignment: Alignment.centerRight,
                child: CustomStatusBadge(
                  label: isVerified ? 'Verified' : 'Unverified',
                  backgroundColor: isVerified
                      ? AppColors.successContainer
                      : AppColors.warningContainer,
                  textColor: isVerified
                      ? AppColors.successText
                      : AppColors.warningText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPhoneField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phone number',
          style: AppTypography.r12.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Obx(
                () => CustomDropdownField<String>(
                  value: controller.countryCode.value,
                  items: const [
                    DropdownMenuItem(value: '+91', child: Text('+91 IN')),
                    DropdownMenuItem(value: '+1', child: Text('+1 US')),
                    DropdownMenuItem(value: '+44', child: Text('+44 UK')),
                    DropdownMenuItem(value: '+971', child: Text('+971 AE')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      controller.countryCode.value = val;
                      controller.isGeneralDirty.value = true;
                    }
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CustomTextField(
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionActions({
    required RxBool dirty,
    required RxBool saving,
    required VoidCallback onSave,
    required VoidCallback onDiscard,
  }) {
    return Obx(() {
      final hasDirty = dirty.value;
      final isSaving = saving.value;
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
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
            enabled: hasDirty && !isSaving,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            onPressed: hasDirty ? onDiscard : null,
          ),
          const SizedBox(width: 10),
          CustomPrimaryButton(
            text: 'Save changes',
            isLoading: isSaving,
            enabled: hasDirty,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.lightSurface,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            onPressed: hasDirty ? onSave : null,
          ),
        ],
      );
    });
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
