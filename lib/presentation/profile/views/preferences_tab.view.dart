import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Preferences profile settings tab (Localization & Appearance).
class PreferencesTabView extends GetView<ProfileController> {
  const PreferencesTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Language & Region Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(
                'Language & region',
                subtitle:
                    'Personal to you. Company-wide defaults are in Settings.',
              ),
              const SizedBox(height: 20),

              if (isDesktop)
                Row(
                  children: [
                    Expanded(child: _buildLanguageDropdown()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTimezoneDropdown()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildDateFormatDropdown()),
                  ],
                )
              else ...[
                _buildLanguageDropdown(),
                const SizedBox(height: 16),
                _buildTimezoneDropdown(),
                const SizedBox(height: 16),
                _buildDateFormatDropdown(),
              ],
              const SizedBox(height: 14),

              Obx(
                () => Text(
                  'Preview: ${controller.datePreview} · ${controller.timePreview}',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Appearance Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(
                'Appearance',
                subtitle: 'Subsyra uses light mode only.',
              ),
              const SizedBox(height: 20),
              _buildThemeCard(
                key: 'light',
                title: 'Light mode',
                subtitle: 'Always on',
                isSelected: true,
                previewBg: AppColors.lightSurface,
                sidebarColor: AppColors.lightInputBackground,
                barColor: AppColors.textMutedLight,
                selectable: false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildSectionActions(),
      ],
    );
  }

  Widget _buildSectionActions() {
    return Obx(() {
      final hasDirty = controller.isPreferencesDirty.value;
      final isSaving = controller.isSavingPreferences.value;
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
            onPressed: hasDirty ? controller.discardPreferences : null,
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
            onPressed: hasDirty ? controller.savePreferences : null,
          ),
        ],
      );
    });
  }

  Widget _buildLanguageDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Language',
          style: AppTypography.r12.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => CustomDropdownField<String>(
            value: controller.selectedLanguage.value,
            items: const [
              DropdownMenuItem(value: 'en-US', child: Text('English (US)')),
              DropdownMenuItem(value: 'en-GB', child: Text('English (UK)')),
              DropdownMenuItem(value: 'hi', child: Text('हिन्दी (Hindi)')),
            ],
            onChanged: (val) {
              if (val != null) {
                controller.selectedLanguage.value = val;
                controller.isPreferencesDirty.value = true;
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimezoneDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time zone',
          style: AppTypography.r12.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => CustomDropdownField<String>(
            value: controller.selectedTimeZone.value,
            items: const [
              DropdownMenuItem(
                value: 'IST',
                child: Text('Asia/Kolkata (IST, UTC+05:30)'),
              ),
              DropdownMenuItem(value: 'UTC', child: Text('UTC')),
              DropdownMenuItem(
                value: 'EST',
                child: Text('America/New_York (EST)'),
              ),
            ],
            onChanged: (val) {
              if (val != null) {
                controller.selectedTimeZone.value = val;
                controller.isPreferencesDirty.value = true;
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateFormatDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date format',
          style: AppTypography.r12.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Obx(
          () => CustomDropdownField<String>(
            value: controller.selectedDateFormat.value,
            items: const [
              DropdownMenuItem(
                value: 'DD.MM.YYYY',
                child: Text('DD.MM.YYYY (default)'),
              ),
              DropdownMenuItem(value: 'DD/MM/YYYY', child: Text('DD/MM/YYYY')),
              DropdownMenuItem(value: 'MM/DD/YYYY', child: Text('MM/DD/YYYY')),
              DropdownMenuItem(value: 'YYYY-MM-DD', child: Text('YYYY-MM-DD')),
            ],
            onChanged: (val) {
              if (val != null) {
                controller.selectedDateFormat.value = val;
                controller.isPreferencesDirty.value = true;
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildThemeCard({
    required String key,
    required String title,
    required String subtitle,
    required bool isSelected,
    required Color previewBg,
    required Color sidebarColor,
    required Color barColor,
    bool selectable = true,
  }) {
    return InkWell(
      onTap: selectable
          ? () {
              controller.selectedTheme.value = key;
              controller.isPreferencesDirty.value = true;
            }
          : null,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: isDesktop ? 220 : double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primaryDark : AppColors.lightBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mini Preview Wireframe
            Container(
              height: 64,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: previewBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.lightBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    decoration: BoxDecoration(
                      color: sidebarColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 8,
                          width: 60,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 8,
                          width: 85,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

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
