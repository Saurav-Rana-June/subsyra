import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/navigation/routes.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/analytics/controllers/analytics.controller.dart';
import 'package:subsyra/presentation/landing/controllers/landing.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Slide-over inspection drawer for inspecting a selected high-impact financial event.
class AnalyticsEventDetailsDrawer extends StatelessWidget {
  const AnalyticsEventDetailsDrawer({
    super.key,
    required this.event,
    required this.onClose,
    this.width = 480.0,
  });

  final AnalyticsEventItem event;
  final VoidCallback onClose;
  final double width;

  @override
  Widget build(BuildContext context) {
    return CustomDrawerWidget(
      width: width,
      isScrollable: true,
      showCloseButton: false,
      onClose: onClose,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.type,
                    style: AppTypography.h3.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${event.name} · ${event.date}',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: onClose,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.x,
                  size: 16,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ),
          ],
        ),
      ),
      footer: Row(
        children: [
          Expanded(
            child: CustomOutlinedButton(
              text: 'Open Invoices',
              height: 48,
              onPressed: () {
                onClose();
                if (Get.isRegistered<LandingController>()) {
                  Get.find<LandingController>().onNavigate(Routes.invoices);
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomPrimaryButton(
              text: 'Open Payments',
              height: 48,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              onPressed: () {
                onClose();
                if (Get.isRegistered<LandingController>()) {
                  Get.find<LandingController>().onNavigate(Routes.payments);
                }
              },
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Amount Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  event.amountFormatted,
                  style: AppTypography.h1.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: event.amountColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'INR · ${event.plan}',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Payment Details Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Payment',
                  style: AppTypography.r13.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                _buildRow(
                  'Payment ID',
                  Text(
                    event.payRef,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildRow(
                  'Status',
                  CustomStatusBadge(
                    label: event.status,
                    backgroundColor: event.statusBg,
                    textColor: event.statusFg,
                    fontSize: 11,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 10),
                _buildRow(
                  'Note',
                  Text(
                    event.note,
                    textAlign: TextAlign.right,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Invoice Details Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invoice',
                  style: AppTypography.r13.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                _buildRow(
                  'Invoice',
                  Text(
                    event.invoice,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, Widget trailing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: AppTypography.r13.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(child: trailing),
      ],
    );
  }
}
