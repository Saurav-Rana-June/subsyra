import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Notifications settings view.
class NotificationsTabView extends GetView<SettingsController> {
  const NotificationsTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Automated Email Triggers Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Automated email triggers',
                subtitle: 'Choose which events email your customers.',
              ),
              const SizedBox(height: 12),
              Obx(
                () => CustomSwitchField(
                  title: 'Upcoming renewal reminder',
                  subtitle: 'Sent 3 days before the next debit.',
                  value: controller.notifyRenewal.value,
                  onChanged: (val) {
                    controller.notifyRenewal.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Payment successful',
                  subtitle: 'Receipt with the invoice attached.',
                  value: controller.notifyPaymentSuccess.value,
                  onChanged: (val) {
                    controller.notifyPaymentSuccess.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Payment failed / action required',
                  subtitle: 'Card expired, insufficient funds or declined.',
                  value: controller.notifyPaymentFailed.value,
                  onChanged: (val) {
                    controller.notifyPaymentFailed.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Subscription activated, upgraded or cancelled',
                  subtitle: 'Confirms plan and status changes.',
                  value: controller.notifySubChange.value,
                  onChanged: (val) {
                    controller.notifySubChange.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Refund processed',
                  subtitle: 'Sent when a refund is completed.',
                  value: controller.notifyRefund.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.notifyRefund.value = val;
                    controller.markDirty();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Sender Identity Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Sender identity',
                subtitle: 'Emails are sent from this address.',
              ),
              const SizedBox(height: 18),
              _buildFormItem(
                label: 'Provider',
                child: Obx(
                  () => CustomDropdownField<String>(
                    value: controller.emailProvider.value,
                    items: const [
                      DropdownMenuItem(
                        value: 'smtp',
                        child: Text('Custom SMTP'),
                      ),
                      DropdownMenuItem(
                        value: 'sendgrid',
                        child: Text('SendGrid'),
                      ),
                      DropdownMenuItem(
                        value: 'postmark',
                        child: Text('Postmark'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) controller.setEmailProvider(val);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Sender name',
                    child: CustomTextField(
                      controller: controller.fromNameController,
                      hintText: 'Subsyra Billing',
                    ),
                  ),
                  _buildFormItem(
                    label: 'Sender email',
                    child: CustomTextField(
                      controller: controller.fromEmailController,
                      hintText: 'billing@subsyra.example',
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Template Preview Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Template preview',
                subtitle:
                    'Preview each email with sample data and send yourself a test.',
              ),
              const SizedBox(height: 16),

              // Template Chips (using CustomSingleSelectionOptionWidget)
              Obx(() {
                final options = controller.emailTemplates.entries
                    .map(
                      (e) => SingleSelectionOption<String>(
                        value: e.key,
                        label: e.value[0],
                      ),
                    )
                    .toList();
                return CustomSingleSelectionOptionWidget<String>(
                  options: options,
                  selectedValue: controller.selectedTemplateKey.value,
                  onChanged: controller.selectTemplate,
                );
              }),
              const SizedBox(height: 16),

              // Email Preview Box
              Obx(() {
                final tpl = controller
                    .emailTemplates[controller.selectedTemplateKey.value]!;
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.lightBorder),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        color: AppColors.lightInputBackground,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'From: ${controller.fromNameController.text} <${controller.fromEmailController.text}>',
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                style: AppTypography.r12.copyWith(
                                  color: AppColors.textPrimaryLight,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Subject: ',
                                    style: TextStyle(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                  TextSpan(
                                    text: tpl[1],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Text(
                          tpl[2],
                          style: AppTypography.r13.copyWith(
                            height: 1.6,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),
              CustomPrimaryButton(
                text: 'Send test email',
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.lightSurface,
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                onPressed: controller.sendTestEmail,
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
    return SizedBox(
      width: 260,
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
          child,
        ],
      ),
    );
  }
}
