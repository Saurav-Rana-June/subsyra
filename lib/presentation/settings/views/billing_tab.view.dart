import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Billing Engine settings view.
class BillingTabView extends GetView<SettingsController> {
  const BillingTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Proration Policy Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Proration policy',
                subtitle: 'How plan changes are charged.',
              ),
              const SizedBox(height: 16),
              Text(
                'When a customer upgrades or downgrades',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => CustomSegmentTab.fromStrings(
                  tabs: const ['Prorate immediately', 'Apply at end of cycle'],
                  selectedTab: controller.prorationPolicy.value == 'immediate'
                      ? 'Prorate immediately'
                      : 'Apply at end of cycle',
                  onTabSelected: (val) {
                    controller.setProration(
                      val == 'Prorate immediately' ? 'immediate' : 'cycle',
                    );
                  },
                  height: 40,
                  backgroundColor: AppColors.lightInputBackground,
                  selectedBackgroundColor: AppColors.primaryDark,
                  unselectedBackgroundColor: Colors.transparent,
                  selectedForegroundColor: AppColors.lightSurface,
                  unselectedForegroundColor: AppColors.textPrimaryLight,
                  borderRadius: BorderRadius.circular(12),
                  tabBorderRadius: BorderRadius.circular(9),
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => Text(
                  controller.prorationHint,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Dunning & Grace Period Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Dunning & grace period',
                subtitle: 'What happens when a recurring payment fails.',
              ),
              const SizedBox(height: 16),
              Obx(
                () => CustomMultiSelectionOptionWidget<int>(
                  label: 'Retry failed payments on day',
                  options: const [1, 2, 3, 5, 7, 10, 14]
                      .map(
                        (d) => MultiSelectionOption<int>(
                          value: d,
                          label: 'Day $d',
                        ),
                      )
                      .toList(),
                  selectedValues: controller.dunningDays.toList(),
                  onChanged: (days) {
                    controller.dunningDays.assignAll(days..sort());
                    controller.markDirty();
                  },
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Grace period before Past Due',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.gracePeriod.value,
                        items: const [
                          DropdownMenuItem(value: '3', child: Text('3 days')),
                          DropdownMenuItem(value: '5', child: Text('5 days')),
                          DropdownMenuItem(value: '7', child: Text('7 days')),
                          DropdownMenuItem(value: '10', child: Text('10 days')),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setGrace(val);
                        },
                      ),
                    ),
                  ),
                  _buildFormItem(
                    label: 'After all retries fail',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.onFailAction.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'keep',
                            child: Text('Keep subscription active'),
                          ),
                          DropdownMenuItem(
                            value: 'pause',
                            child: Text('Pause access'),
                          ),
                          DropdownMenuItem(
                            value: 'cancel',
                            child: Text('Cancel automatically'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setOnFail(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Obx(
                () => CustomInfoBanner.info(
                  showIcon: false,
                  description: controller.dunningSummary,
                  descriptionStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.infoText,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Cancellation & Pause Policy Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Cancellation & pause policy'),
              const SizedBox(height: 10),
              Obx(
                () => CustomSwitchField(
                  title: 'Allow self-serve cancellation',
                  subtitle:
                      'Customers can cancel from the customer portal. Off means they must contact support.',
                  value: controller.selfCancelEnabled.value,
                  onChanged: (val) {
                    controller.selfCancelEnabled.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Allow customers to pause',
                  subtitle:
                      'Pausing stops billing and access until the customer resumes.',
                  value: controller.pauseEnabled.value,
                  onChanged: (val) {
                    controller.pauseEnabled.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(() {
                if (!controller.pauseEnabled.value) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: SizedBox(
                    width: 260,
                    child: CustomDropdownField<String>(
                      label: 'Maximum pause length',
                      value: controller.pauseCycles.value,
                      items: const [
                        DropdownMenuItem(
                          value: '1',
                          child: Text('1 billing cycle'),
                        ),
                        DropdownMenuItem(
                          value: '2',
                          child: Text('2 billing cycles'),
                        ),
                        DropdownMenuItem(
                          value: '3',
                          child: Text('3 billing cycles'),
                        ),
                        DropdownMenuItem(
                          value: '6',
                          child: Text('6 billing cycles'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) controller.setPauseCycles(val);
                      },
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Free Trial Rules Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Free trial rules'),
              const SizedBox(height: 10),
              Obx(
                () => CustomSwitchField(
                  title: 'Require a card to start a trial',
                  subtitle:
                      'Reduces trial abuse and lets the trial convert without extra steps.',
                  value: controller.cardForTrial.value,
                  onChanged: (val) {
                    controller.cardForTrial.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Auto-convert trials to paid',
                  subtitle: 'Charge the saved card when the trial ends.',
                  value: controller.autoConvertTrial.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.autoConvertTrial.value = val;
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
