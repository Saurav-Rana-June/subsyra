import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Payment Gateways settings view.
class GatewaysTabView extends GetView<SettingsController> {
  const GatewaysTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Environment Selector Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Environment',
                subtitle: 'Switch between sandbox and production credentials.',
              ),
              const SizedBox(height: 16),
              Obx(
                () => CustomSegmentTab.fromStrings(
                  tabs: const ['Test mode', 'Live mode'],
                  selectedTab: controller.gatewayMode.value == 'test'
                      ? 'Test mode'
                      : 'Live mode',
                  onTabSelected: (val) {
                    controller.setGatewayMode(
                      val == 'Test mode' ? 'test' : 'live',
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
              const SizedBox(height: 14),
              Obx(() {
                final isLive = controller.gatewayMode.value == 'live';
                if (isLive) {
                  return const CustomInfoBanner.success(
                    showIcon: false,
                    title: 'Live mode.',
                    description:
                        'Real customers are charged with production credentials.',
                  );
                }
                return const CustomInfoBanner.warning(
                  showIcon: false,
                  title: 'Test mode.',
                  description:
                      'Sandbox credentials are used and no real money moves.',
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Razorpay Gateway Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'Razorpay',
                    subtitle: 'Primary gateway for INR payments.',
                  ),
                  const CustomStatusBadge(
                    label: 'Connected',
                    backgroundColor: AppColors.successContainer,
                    textColor: AppColors.successText,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Key ID',
                    child: CustomTextField(
                      controller: controller.rzIdController,
                      hintText: 'rzp_test_…',
                    ),
                  ),
                  Obx(
                    () => _buildFormItem(
                      label: 'Key secret',
                      child: CustomTextField(
                        controller: controller.rzSecretController,
                        obscureText: !controller.rzRevealSecret.value,
                        hintText: 'Secret',
                      ),
                    ),
                  ),
                  Obx(
                    () => _buildFormItem(
                      label: 'Webhook secret',
                      child: CustomTextField(
                        controller: controller.rzHookController,
                        obscureText: !controller.rzRevealSecret.value,
                        hintText: 'Webhook secret',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(
                () => CustomOutlinedButton(
                  text: controller.rzRevealSecret.value
                      ? 'Hide secrets'
                      : 'Show secrets',
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  onPressed: controller.toggleRzSecret,
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => CustomSwitchField(
                  title: 'Auto-capture payments',
                  subtitle:
                      'Capture authorized payments immediately instead of manually.',
                  value: controller.rzAutoCapture.value,
                  onChanged: (val) {
                    controller.rzAutoCapture.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Enable UPI AutoPay',
                  subtitle:
                      'Lets customers set up recurring UPI mandates for renewals.',
                  value: controller.rzUpiAutopay.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.rzUpiAutopay.value = val;
                    controller.markDirty();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Stripe Gateway Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'Stripe',
                    subtitle: 'Cards and wallets for international customers.',
                  ),
                  const CustomStatusBadge(
                    label: 'Not verified',
                    backgroundColor: AppColors.warningContainer,
                    textColor: AppColors.warningText,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Publishable key',
                    child: CustomTextField(
                      controller: controller.stPubController,
                      hintText: 'pk_test_…',
                    ),
                  ),
                  Obx(
                    () => _buildFormItem(
                      label: 'Secret key',
                      child: CustomTextField(
                        controller: controller.stSecretController,
                        obscureText: !controller.stRevealSecret.value,
                        hintText: 'Secret key',
                      ),
                    ),
                  ),
                  Obx(
                    () => _buildFormItem(
                      label: 'Webhook signing secret',
                      child: CustomTextField(
                        controller: controller.stHookController,
                        obscureText: !controller.stRevealSecret.value,
                        hintText: 'Webhook signing secret',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(
                () => CustomOutlinedButton(
                  text: controller.stRevealSecret.value
                      ? 'Hide secrets'
                      : 'Show secrets',
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  onPressed: controller.toggleStSecret,
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => CustomSwitchField(
                  title: 'Apple Pay',
                  subtitle: 'Show Apple Pay on supported devices.',
                  value: controller.stApplePay.value,
                  onChanged: (val) {
                    controller.stApplePay.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              Obx(
                () => CustomSwitchField(
                  title: 'Google Pay',
                  subtitle: 'Show Google Pay on supported devices.',
                  value: controller.stGooglePay.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.stGooglePay.value = val;
                    controller.markDirty();
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Manual Bank Transfer Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Manual / bank transfer (NEFT, RTGS)',
                subtitle: 'Offline payments reconciled by your team.',
              ),
              const SizedBox(height: 12),
              Obx(
                () => CustomSwitchField(
                  title: 'Accept manual bank transfers',
                  subtitle:
                      'Customers can pay an invoice offline by NEFT or RTGS.',
                  value: controller.manualBankTransferEnabled.value,
                  showDivider: false,
                  onChanged: (val) {
                    controller.manualBankTransferEnabled.value = val;
                    controller.markDirty();
                  },
                ),
              ),
              const SizedBox(height: 12),
              _buildLabel(
                'Reconciliation instructions',
                child: CustomTextField(
                  controller: controller.manualInstructionsController,
                  hintText: 'Instructions shown on offline invoices',
                  maxLines: 3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Smart Routing Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                'Smart routing',
                subtitle: 'Fallback when the primary gateway fails or is down.',
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildFormItem(
                    label: 'Primary gateway',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.primaryGateway.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'razorpay',
                            child: Text('Razorpay'),
                          ),
                          DropdownMenuItem(
                            value: 'stripe',
                            child: Text('Stripe'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setPrimaryGateway(val);
                        },
                      ),
                    ),
                  ),
                  _buildFormItem(
                    label: 'Fallback gateway',
                    child: Obx(
                      () => CustomDropdownField<String>(
                        value: controller.fallbackGateway.value,
                        items: const [
                          DropdownMenuItem(
                            value: 'stripe',
                            child: Text('Stripe'),
                          ),
                          DropdownMenuItem(
                            value: 'razorpay',
                            child: Text('Razorpay'),
                          ),
                          DropdownMenuItem(
                            value: 'none',
                            child: Text('No fallback'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) controller.setFallbackGateway(val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Obx(
                () => Text(
                  controller.routingHint,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                    height: 1.5,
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
}
