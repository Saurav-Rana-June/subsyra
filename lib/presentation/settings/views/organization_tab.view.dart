import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Organization Profile settings view.
class OrganizationTabView extends GetView<SettingsController> {
  const OrganizationTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Company Information Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Company information',
                subtitle: 'Shown on invoices, receipts and customer emails.',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Business name',
                    child: CustomTextField(
                      controller: controller.orgNameController,
                      hintText: 'Business name',
                    ),
                  ),
                  _buildFormItem(
                    label: 'Legal entity name',
                    child: CustomTextField(
                      controller: controller.orgLegalController,
                      hintText: 'Legal entity name',
                    ),
                  ),
                  _buildFormItem(
                    label: 'Primary business email',
                    child: CustomTextField(
                      controller: controller.orgEmailController,
                      hintText: 'billing@company.com',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                  _buildFormItem(
                    label: 'Support phone',
                    child: CustomTextField(
                      controller: controller.orgPhoneController,
                      hintText: '+91 90000 00000',
                      keyboardType: TextInputType.phone,
                    ),
                  ),
                  _buildFormItem(
                    label: 'Website URL',
                    child: CustomTextField(
                      controller: controller.orgWebsiteController,
                      hintText: 'https://company.example',
                      keyboardType: TextInputType.url,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildLabel(
                'Corporate address',
                child: CustomTextField(
                  controller: controller.orgAddressController,
                  hintText: 'Corporate office address',
                  maxLines: 3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Brand Assets Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Brand assets',
                subtitle:
                    'Used on customer-facing invoices and checkout links.',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildUploadBox(
                    label: 'Logo · light mode',
                    dropText: 'Logo preview',
                    isDark: false,
                    onUpload: () => controller.triggerUpload('light mode logo'),
                  ),
                  _buildUploadBox(
                    label: 'Logo · dark mode',
                    dropText: 'Logo preview',
                    isDark: true,
                    onUpload: () => controller.triggerUpload('dark mode logo'),
                  ),
                  _buildUploadBox(
                    label: 'Favicon',
                    dropText: '32×32',
                    isDark: false,
                    boxWidth: 120,
                    onUpload: () => controller.triggerUpload('favicon'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Brand Accent Colour Picker
              _buildLabel(
                'Brand accent colour',
                child: Obx(() {
                  final current = controller.currentAccent;
                  return Row(
                    children: [
                      ...controller.swatches.map((swatch) {
                        final isSelected =
                            controller.selectedAccentKey.value == swatch.key;
                        return Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () => controller.setAccent(swatch.key),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: swatch.color,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.lightSurface,
                                        width: 2,
                                      )
                                    : null,
                                boxShadow: isSelected
                                    ? [
                                        const BoxShadow(
                                          color: AppColors.textPrimaryLight,
                                          spreadRadius: 2,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }),
                      const SizedBox(width: 8),
                      Text(
                        '${current.name} · #${current.color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 16),

              // Invoice Accent Banner Preview
              Obx(() {
                final current = controller.currentAccent;
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.lightBorder),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(height: 10, color: current.color),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Invoice preview',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Accent shown on invoice header and checkout buttons',
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Localization & Defaults Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Localization & defaults',
                subtitle: 'Applied across dashboards, invoices and exports.',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Default currency',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.currency.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'INR',
                            child: Text('INR ₹ · Indian Rupee'),
                          ),
                          DropdownMenuItem(
                            value: 'USD',
                            child: Text('USD \$ · US Dollar'),
                          ),
                          DropdownMenuItem(
                            value: 'EUR',
                            child: Text('EUR € · Euro'),
                          ),
                          DropdownMenuItem(
                            value: 'GBP',
                            child: Text('GBP £ · Pound Sterling'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setCurrency(val);
                        },
                      ),
                    ),
                  ),
                  _buildFormItem(
                    label: 'Time zone',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.timezone.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'IST',
                            child: Text('Asia/Kolkata (IST, UTC+05:30)'),
                          ),
                          DropdownMenuItem(
                            value: 'GST',
                            child: Text('Asia/Dubai (GST, UTC+04:00)'),
                          ),
                          DropdownMenuItem(
                            value: 'GMT',
                            child: Text('Europe/London (GMT)'),
                          ),
                          DropdownMenuItem(
                            value: 'EST',
                            child: Text('America/New_York (EST)'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setTimezone(val);
                        },
                      ),
                    ),
                  ),
                  _buildFormItem(
                    label: 'Date format',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.dateFormat.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'DD.MM.YYYY',
                            child: Text('DD.MM.YYYY (default)'),
                          ),
                          DropdownMenuItem(
                            value: 'DD/MM/YYYY',
                            child: Text('DD/MM/YYYY'),
                          ),
                          DropdownMenuItem(
                            value: 'YYYY-MM-DD',
                            child: Text('YYYY-MM-DD'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setDateFormat(val);
                        },
                      ),
                    ),
                  ),
                  _buildFormItem(
                    label: 'Fiscal year starts',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.fiscalYear.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'April',
                            child: Text('April'),
                          ),
                          DropdownMenuItem(
                            value: 'January',
                            child: Text('January'),
                          ),
                          DropdownMenuItem(value: 'July', child: Text('July')),
                          DropdownMenuItem(
                            value: 'October',
                            child: Text('October'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setFiscalYear(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(
                () => Text(
                  'Preview: ${controller.datePreview} · ${controller.currencySymbol}1,768.82',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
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

  Widget _buildFormItem({required String label, required Widget child}) {
    return SizedBox(width: 260, child: _buildLabel(label, child: child));
  }

  Widget _buildLabel(String label, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.r12.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _buildUploadBox({
    required String label,
    required String dropText,
    required bool isDark,
    required VoidCallback onUpload,
    double boxWidth = 200,
  }) {
    return SizedBox(
      width: boxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 88,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.badgeDarkBackground
                  : AppColors.lightInputBackground,
              border: Border.all(
                color: isDark ? AppColors.textHintDark : AppColors.dashedBorder,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              dropText,
              style: TextStyle(
                fontSize: 12,
                color: isDark
                    ? AppColors.textMutedLight
                    : AppColors.textSecondaryLight,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: CustomOutlinedButton(
              text: 'Upload',
              iconData: LucideIcons.upload,
              iconSize: 14,
              iconSpacing: 6,
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              onPressed: onUpload,
            ),
          ),
        ],
      ),
    );
  }
}
