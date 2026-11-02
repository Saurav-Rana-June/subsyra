import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Tax & Invoicing settings view.
class TaxTabView extends GetView<SettingsController> {
  const TaxTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // GST / Tax Configuration Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('GST / tax configuration'),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Merchant GSTIN',
                    child: CustomTextField(
                      controller: controller.gstinController,
                      hintText: '29ABCDE1234F1Z5',
                    ),
                  ),
                  _buildFormItem(
                    label: 'PAN',
                    child: CustomTextField(
                      controller: controller.panController,
                      hintText: 'ABCDE1234F',
                    ),
                  ),
                  _buildFormItem(
                    label: 'Default GST rate',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.gstRate.value,
                        items: const [
                          DropdownMenuItem(
                            value: '18igst',
                            child: Text('18% IGST'),
                          ),
                          DropdownMenuItem(
                            value: '18split',
                            child: Text('9% CGST + 9% SGST'),
                          ),
                          DropdownMenuItem(value: '12', child: Text('12% GST')),
                          DropdownMenuItem(value: '5', child: Text('5% GST')),
                          DropdownMenuItem(
                            value: '0',
                            child: Text('Exempt (0%)'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setGstRate(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Obx(
                () => CustomSwitchField(
                  title: 'Reverse charge mechanism (RCM)',
                  subtitle:
                      'Mark invoices as reverse charge where the recipient pays the GST.',
                  value: controller.rcmEnabled.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.rcmEnabled.value = val;
                    controller.markDirty();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Invoice Numbering Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Invoice numbering',
                subtitle: 'Auto-increments with every issued invoice.',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Invoice prefix',
                    child: CustomTextField(
                      controller: controller.invPrefixController,
                      hintText: 'INV-2026-',
                    ),
                  ),
                  _buildFormItem(
                    label: 'Starting number',
                    child: CustomTextField(
                      controller: controller.invStartNumberController,
                      hintText: '1',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(
                () => RichText(
                  text: TextSpan(
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                    children: [
                      const TextSpan(text: 'Next invoice number: '),
                      TextSpan(
                        text: controller.nextInvoiceNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Terms, Notes & Signature Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Terms, notes & signature'),
              const SizedBox(height: 18),
              _buildFormItem(
                label: 'Default payment terms',
                child: Obx(
                  () => CustomDropdownField<String>(
                    value: controller.paymentTerms.value,
                    items: const [
                      DropdownMenuItem(
                        value: 'receipt',
                        child: Text('Due on receipt'),
                      ),
                      DropdownMenuItem(value: '15', child: Text('Net 15')),
                      DropdownMenuItem(value: '30', child: Text('Net 30')),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.setPaymentTerms(val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildLabel(
                'Invoice notes',
                child: CustomTextField(
                  controller: controller.invoiceNotesController,
                  hintText: 'Notes printed at bottom of PDF invoices',
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 16),
              _buildLabel(
                'Bank transfer details',
                child: CustomTextField(
                  controller: controller.invoiceBankDetailsController,
                  hintText: 'Bank details for wire transfers',
                  maxLines: 3,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 140,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.lightInputBackground,
                      border: Border.all(
                        color: const Color(0xFFB9BCC6),
                        style: BorderStyle.solid,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Signature stamp',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  CustomOutlinedButton(
                    text: 'Upload signature',
                    iconData: LucideIcons.upload,
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    onPressed: () =>
                        controller.triggerUpload('authorized signature stamp'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Obx(
                () => CustomSwitchField(
                  title: 'Auto-invoicing',
                  subtitle:
                      'Generate and email a PDF invoice after every successful charge.',
                  value: controller.autoInvoiceEnabled.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.autoInvoiceEnabled.value = val;
                    controller.markDirty();
                  },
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
}
