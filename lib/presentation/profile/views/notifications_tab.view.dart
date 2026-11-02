import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/profile/controllers/profile.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Notifications profile settings tab (Personal alert preferences).
class NotificationsTabView extends GetView<ProfileController> {
  const NotificationsTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return CustomPrimaryCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            'Your notifications',
            subtitle: 'These affect only you, not your customers.',
          ),
          const SizedBox(height: 16),

          // Security Alerts
          Obx(
            () => CustomSwitchField(
              title: 'Security alerts',
              subtitle: 'Unrecognised logins and new API token creation.',
              value: controller.securityAlerts.value,
              onChanged: (val) {
                controller.securityAlerts.value = val;
                controller.isDirty.value = true;
              },
            ),
          ),

          // Billing Summaries
          Obx(
            () => CustomSwitchField(
              title: 'Billing summaries',
              subtitle: 'A snapshot of subscriptions and revenue.',
              value: controller.billingSummaries.value,
              onChanged: (val) {
                controller.billingSummaries.value = val;
                controller.isDirty.value = true;
              },
            ),
          ),

          // Payment Failures
          Obx(
            () => CustomSwitchField(
              title: 'Payment failures',
              subtitle: 'Critical dunning failures that need attention.',
              value: controller.paymentFailures.value,
              onChanged: (val) {
                controller.paymentFailures.value = val;
                controller.isDirty.value = true;
              },
            ),
          ),

          // Product Updates
          Obx(
            () => CustomSwitchField(
              title: 'Product updates',
              subtitle: 'Subsyra feature changelogs.',
              value: controller.productUpdates.value,
              showDivider: false,
              onChanged: (val) {
                controller.productUpdates.value = val;
                controller.isDirty.value = true;
              },
            ),
          ),
          const SizedBox(height: 16),

          // Billing Frequency (Conditional)
          Obx(() {
            if (!controller.billingSummaries.value) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SizedBox(
                width: isDesktop ? 300 : double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Billing summary frequency',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomDropdownField<String>(
                      value: controller.billingFrequency.value,
                      items: const [
                        DropdownMenuItem(
                          value: 'daily',
                          child: Text('Daily, 9:00 AM'),
                        ),
                        DropdownMenuItem(
                          value: 'weekly',
                          child: Text('Weekly, Monday 9:00 AM'),
                        ),
                        DropdownMenuItem(
                          value: 'monthly',
                          child: Text('Monthly, 1st'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          controller.billingFrequency.value = val;
                          controller.isDirty.value = true;
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          }),

          // Hint
          Text(
            'Security alerts for unrecognised logins are recommended to stay on.',
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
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
