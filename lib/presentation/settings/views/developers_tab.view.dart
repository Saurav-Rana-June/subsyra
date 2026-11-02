import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/settings/controllers/settings.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Developers (API Keys & Webhooks) settings view.
class DevelopersTabView extends GetView<SettingsController> {
  const DevelopersTabView({super.key, required this.isDesktop});

  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // API Keys Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'API keys',
                    subtitle:
                        'Create and revoke keys. Secret keys must never be shared.',
                  ),
                  CustomPrimaryButton(
                    text: '+ Create key',
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: AppColors.lightSurface,
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    onPressed: controller.openCreateKeyModal,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // API Keys Table
              Obx(
                () => CustomPaginatedTable(
                  minTableWidth: 840,
                  currentPage: 1,
                  totalPages: 1,
                  showFooter: false,
                  columns: const [
                    CustomTableColumn(label: 'Name', flex: 16),
                    CustomTableColumn(label: 'Key', flex: 26),
                    CustomTableColumn(label: 'Scope', flex: 12),
                    CustomTableColumn(label: 'Created', flex: 11),
                    CustomTableColumn(label: 'Last used', flex: 11),
                    CustomTableColumn(
                      label: '',
                      fixedWidth: 90,
                      alignment: Alignment.centerRight,
                    ),
                  ],
                  rows: controller.apiKeys.map((k) {
                    final isSecret = k.type == 'Secret';
                    final displayKey = controller.getDisplayKey(k);
                    final isRevealed =
                        controller.revealedApiKeys[k.id] ?? false;

                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.lightBorderSubtle,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  k.name,
                                  style: AppTypography.r13.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimaryLight,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                CustomStatusBadge(
                                  label: k.type,
                                  backgroundColor: isSecret
                                      ? AppColors.badgeDarkBackground
                                      : AppColors.infoContainer,
                                  textColor: isSecret
                                      ? AppColors.badgeDarkText
                                      : AppColors.infoText,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  fontSize: 10,
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 26,
                            child: Container(
                              margin: const EdgeInsets.only(right: 16),
                              padding: const EdgeInsets.only(
                                left: 10,
                                right: 6,
                                top: 2,
                                bottom: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.lightInputBackground,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      displayKey,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 12,
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    icon: Icon(
                                      isRevealed
                                          ? LucideIcons.eyeOff
                                          : LucideIcons.eye,
                                      size: 15,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                    tooltip: isRevealed
                                        ? 'Hide key'
                                        : 'Show key',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    splashRadius: 16,
                                    onPressed: () =>
                                        controller.toggleKeyVisibility(k.id),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(
                                      LucideIcons.copy,
                                      size: 15,
                                      color: AppColors.textSecondaryLight,
                                    ),
                                    tooltip: 'Copy key',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    splashRadius: 16,
                                    onPressed: () => controller.showNotice(
                                      'Copied the ${k.name} key to clipboard.',
                                      isSuccess: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 12,
                            child: Text(
                              k.scope,
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 11,
                            child: Text(
                              k.created,
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 11,
                            child: Text(
                              k.lastUsed,
                              style: AppTypography.r12.copyWith(
                                color: AppColors.textSecondaryLight,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 90,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: CustomTextButton(
                                text: 'Revoke',
                                foregroundColor: AppColors.dangerText,
                                height: 36,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                onPressed: () => controller.revokeApiKey(k),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Webhook Endpoints Card
        CustomPrimaryCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader(
                    'Webhook endpoints',
                    subtitle: 'Subsyra sends signed events to these URLs.',
                  ),
                  CustomOutlinedButton(
                    text: '+ Add endpoint',
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    onPressed: () => controller.showNotice(
                      'Add an endpoint URL and choose events to dispatch.',
                      isSuccess: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Endpoints List
              Obx(
                () => Column(
                  children: controller.webhookEndpoints.asMap().entries.map((
                    entry,
                  ) {
                    final idx = entry.key;
                    final w = entry.value;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.lightBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      w.url,
                                      style: AppTypography.r13.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimaryLight,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      w.summary,
                                      style: AppTypography.r12.copyWith(
                                        color: AppColors.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  CustomStatusBadge(
                                    label: w.status,
                                    backgroundColor: w.isActive
                                        ? AppColors.successContainer
                                        : AppColors.dangerContainer,
                                    textColor: w.isActive
                                        ? AppColors.successText
                                        : AppColors.dangerText,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  CustomOutlinedButton(
                                    text: 'Delivery logs',
                                    height: 38,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    onPressed: () =>
                                        controller.openLogsDrawer(idx),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Events: ${w.eventsText}',
                            style: AppTypography.r12.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondaryLight,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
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
}
