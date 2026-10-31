import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Single refund record entry for [PaymentDetailsViewerWidget].
class PaymentDetailsRefundItem {
  const PaymentDetailsRefundItem({
    required this.id,
    required this.providerRefundId,
    required this.amount,
    this.currency = 'INR',
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  final dynamic id;
  final String providerRefundId;
  final double amount;
  final String currency;
  final String reason;
  final String status;
  final DateTime createdAt;

  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';

  String get dateFormatted {
    final m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][createdAt.month - 1];
    final day = createdAt.day.toString().padLeft(2, '0');
    final year = createdAt.year;
    final hour = createdAt.hour % 12 == 0 ? 12 : createdAt.hour % 12;
    final minute = createdAt.minute.toString().padLeft(2, '0');
    final period = createdAt.hour >= 12 ? 'PM' : 'AM';
    return '$m $day, $year, $hour:$minute $period';
  }
}

/// Structured data model representing a payment transaction for [PaymentDetailsViewerWidget].
class PaymentDetailsViewerData {
  const PaymentDetailsViewerData({
    required this.id,
    required this.providerPaymentId,
    required this.providerOrderId,
    required this.subscriptionId,
    required this.customerName,
    required this.customerEmail,
    required this.amount,
    this.currency = 'INR',
    required this.method,
    this.methodIcon = LucideIcons.creditCard,
    required this.status,
    required this.createdAt,
    this.failureReason,
    this.refundedAmount = 0.0,
    this.refunds = const [],
    this.gatewayName = 'Razorpay',
    this.metadataDetails,
  });

  final String id;
  final String providerPaymentId;
  final String providerOrderId;
  final String subscriptionId;
  final String customerName;
  final String customerEmail;
  final double amount;
  final String currency;
  final String method;
  final IconData methodIcon;
  final String status;
  final DateTime createdAt;
  final String? failureReason;
  final double refundedAmount;
  final List<PaymentDetailsRefundItem> refunds;
  final String gatewayName;
  final Map<String, String>? metadataDetails;

  double get remainingRefundable =>
      (amount - refundedAmount).clamp(0.0, double.infinity);

  bool get canRefund =>
      (status.toUpperCase() == 'SUCCESS' ||
          status.toUpperCase() == 'PARTIALLY_REFUNDED') &&
      remainingRefundable > 0.01;

  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';
  String get refundedFormatted => '₹${refundedAmount.toStringAsFixed(2)}';
  String get remainingFormatted => '₹${remainingRefundable.toStringAsFixed(2)}';

  String get dateFormatted {
    final m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][createdAt.month - 1];
    final day = createdAt.day.toString().padLeft(2, '0');
    final year = createdAt.year;
    final hour = createdAt.hour % 12 == 0 ? 12 : createdAt.hour % 12;
    final minute = createdAt.minute.toString().padLeft(2, '0');
    final period = createdAt.hour >= 12 ? 'PM' : 'AM';
    return '$m $day, $year, $hour:$minute $period';
  }
}

/// Global, reusable payment diagnostic and ledger viewer drawer component.
///
/// Designed to mirror the aesthetic and clean structural patterns of [InvoiceViewerWidget]:
/// - Header with prominent transaction ID and color-coded [CustomStatusBadge].
/// - Customer metadata wrap (Customer profile, Timestamp, Payment Method).
/// - Amount & Gateway settlement card with dual-verification gateway branding.
/// - Optional failure diagnostic banner when transactions are declined.
/// - Structured Key-Value Metadata box for gateway identifiers & references.
/// - Clean itemized refund history ledger card.
/// - Standardized 48px action footer: 'Issue Refund', 'Retry Payment', and 'Download Receipt'.
///
/// Can be presented declaratively inside a [Stack] as an overlay drawer, or imperatively
/// via [PaymentDetailsViewerWidget.show].
class PaymentDetailsViewerWidget extends StatelessWidget {
  const PaymentDetailsViewerWidget({
    super.key,
    this.data,
    this.paymentId,
    this.providerPaymentId,
    this.providerOrderId,
    this.subscriptionId,
    this.customerName,
    this.customerEmail,
    this.amount,
    this.currency,
    this.method,
    this.methodIcon,
    this.status,
    this.createdAt,
    this.failureReason,
    this.refundedAmount,
    this.refunds,
    this.gatewayName,
    this.metadataDetails,
    this.onClose,
    this.onIssueRefund,
    this.onDownloadReceipt,
    this.onRetryPayment,
    this.width = 480.0,
  });

  /// Optional bundled data model. If supplied, its fields are used as defaults.
  final PaymentDetailsViewerData? data;

  /// Transaction reference identifier (e.g. `PAY-8921`).
  final String? paymentId;

  /// Provider gateway payment identifier (e.g. `pay_P0918237192`).
  final String? providerPaymentId;

  /// Provider gateway order identifier (e.g. `order_O99182371`).
  final String? providerOrderId;

  /// Subscription identifier (e.g. `SUB-1042`).
  final String? subscriptionId;

  /// Customer display name.
  final String? customerName;

  /// Customer email address.
  final String? customerEmail;

  /// Gross transaction amount.
  final double? amount;

  /// Currency code (defaults to 'INR').
  final String? currency;

  /// Payment method label (e.g. `UPI · Google Pay`, `Credit Card · Visa 4242`).
  final String? method;

  /// Payment method icon.
  final IconData? methodIcon;

  /// Transaction status string (`SUCCESS`, `PENDING`, `FAILED`, `REFUNDED`, `PARTIALLY_REFUNDED`).
  final String? status;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Reason why payment was declined or failed, if any.
  final String? failureReason;

  /// Cumulative refunded amount.
  final double? refundedAmount;

  /// Itemized list of processed refunds.
  final List<PaymentDetailsRefundItem>? refunds;

  /// Payment gateway processor name (defaults to 'Razorpay').
  final String? gatewayName;

  /// Custom key-value pairs displayed in the metadata card.
  final Map<String, String>? metadataDetails;

  /// Callback when the close icon or backdrop barrier is tapped.
  final VoidCallback? onClose;

  /// Callback when the Issue Refund action is tapped.
  final VoidCallback? onIssueRefund;

  /// Callback when the Download Receipt action is tapped.
  final VoidCallback? onDownloadReceipt;

  /// Callback when the Retry Payment action is tapped.
  final VoidCallback? onRetryPayment;

  /// Drawer width constraint (defaults to 480.0).
  final double width;

  /// Displays the payment details viewer as an animated drawer dialog route.
  static Future<T?> show<T>({
    required BuildContext context,
    required PaymentDetailsViewerData data,
    VoidCallback? onIssueRefund,
    VoidCallback? onDownloadReceipt,
    VoidCallback? onRetryPayment,
  }) {
    return CustomDrawerWidget.show<T>(
      context: context,
      width: 480.0,
      builder: (ctx, close) => PaymentDetailsViewerWidget(
        data: data,
        onClose: close,
        onIssueRefund: onIssueRefund,
        onDownloadReceipt: onDownloadReceipt,
        onRetryPayment: onRetryPayment,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveId = paymentId ?? data?.id ?? 'PAY-0000';
    final effectiveStatus = (status ?? data?.status ?? 'SUCCESS').toUpperCase();
    final effectiveAmount = amount ?? data?.amount ?? 0.0;
    final effectiveRefunded = refundedAmount ?? data?.refundedAmount ?? 0.0;
    final effectiveRemaining = (effectiveAmount - effectiveRefunded).clamp(
      0.0,
      double.infinity,
    );
    final effectiveCustomerName =
        customerName ?? data?.customerName ?? 'Customer';
    final effectiveCustomerEmail = customerEmail ?? data?.customerEmail;
    final effectiveMethod = method ?? data?.method ?? 'Credit Card';
    final effectiveMethodIcon =
        methodIcon ?? data?.methodIcon ?? LucideIcons.creditCard;
    final effectiveGatewayName = gatewayName ?? data?.gatewayName ?? 'Razorpay';
    final effectiveFailure = failureReason ?? data?.failureReason;
    final effectiveRefunds = refunds ?? data?.refunds ?? const [];
    final effectiveCurrency = currency ?? data?.currency ?? 'INR';

    final effectiveDateFormatted = _formatDateTime(
      createdAt ?? data?.createdAt,
    );

    final canRefund =
        (effectiveStatus == 'SUCCESS' ||
            effectiveStatus == 'PARTIALLY_REFUNDED') &&
        effectiveRemaining > 0.01;
    final isFailed = effectiveStatus == 'FAILED';

    // Build default metadata map if none provided
    final resolvedMetadata = <String, String>{
      'Provider Payment ID':
          providerPaymentId ?? data?.providerPaymentId ?? '—',
      'Provider Order ID': providerOrderId ?? data?.providerOrderId ?? '—',
      'Subscription Reference': subscriptionId ?? data?.subscriptionId ?? '—',
      'Billing Currency': effectiveCurrency,
      if (metadataDetails != null) ...metadataDetails!,
    };

    return CustomDrawerWidget(
      width: width,
      isScrollable: true,
      onClose: onClose ?? () {},
      titleWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            effectiveId,
            style: AppTypography.h3.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          _buildStatusBadge(effectiveStatus),
        ],
      ),
      footer: Row(
        children: [
          if (canRefund && onIssueRefund != null) ...[
            Expanded(
              child: CustomOutlinedButton(
                text: 'Issue Refund',
                iconData: LucideIcons.rotateCcw,
                height: 48,
                onPressed: onIssueRefund,
              ),
            ),
            const SizedBox(width: 12),
          ],
          if (isFailed && onRetryPayment != null) ...[
            Expanded(
              child: CustomOutlinedButton(
                text: 'Retry Payment',
                iconData: LucideIcons.refreshCw,
                height: 48,
                onPressed: onRetryPayment,
              ),
            ),
            const SizedBox(width: 12),
          ],
          if (onDownloadReceipt != null)
            Expanded(
              child: CustomPrimaryButton(
                text: 'Download Receipt',
                iconData: LucideIcons.download,
                height: 48,
                backgroundColor: AppColors.primaryDark,
                foregroundColor: Colors.white,
                onPressed: onDownloadReceipt,
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Customer, Timestamp & Method Wrap (matching InvoiceViewerWidget)
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    effectiveCustomerName,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  if (effectiveCustomerEmail != null)
                    Text(
                      effectiveCustomerEmail,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Timestamp',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    effectiveDateFormatted,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Method',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        effectiveMethodIcon,
                        size: 14,
                        color: AppColors.textSecondaryLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        effectiveMethod,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 2. Amount & Settlement Highlight Banner Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.lightBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL PAID AMOUNT',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${effectiveAmount.toStringAsFixed(2)}',
                      style: AppTypography.h2.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    if (effectiveRefunded > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Refunded: ₹${effectiveRefunded.toStringAsFixed(2)}  •  Remaining: ₹${effectiveRemaining.toStringAsFixed(2)}',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.infoText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'GATEWAY',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.infoContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.shieldCheck,
                            size: 13,
                            color: AppColors.infoText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            effectiveGatewayName.toUpperCase(),
                            style: AppTypography.r12.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.infoText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 3. Failure Diagnostic Banner (if failed)
          if (effectiveFailure != null && effectiveFailure.isNotEmpty) ...[
            CustomInfoBanner.danger(
              title: 'Transaction Declined by Gateway',
              description: effectiveFailure,
            ),
            const SizedBox(height: 20),
          ],

          // 4. Structured Key-Value Metadata Details Box (matching InvoiceViewerWidget)
          Text(
            'Gateway & Subscription References',
            style: AppTypography.r13.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: resolvedMetadata.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        e.key,
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          e.value,
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),

          // 5. Refund Audit History Section
          if (effectiveRefunds.isNotEmpty) ...[
            Text(
              'Refund History',
              style: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 10),
            for (final rfnd in effectiveRefunds)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.lightBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            rfnd.providerRefundId,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          CustomStatusBadge.info(
                            label: '-${rfnd.amountFormatted}',
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rfnd.reason,
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rfnd.dateFormatted,
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textMutedLight,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
        return const CustomStatusBadge.success(label: 'Success');
      case 'PENDING':
        return const CustomStatusBadge.warning(label: 'Pending');
      case 'FAILED':
        return const CustomStatusBadge.danger(label: 'Failed');
      case 'REFUNDED':
        return const CustomStatusBadge.info(label: 'Refunded');
      case 'PARTIALLY_REFUNDED':
        return const CustomStatusBadge(
          label: 'Partially Refunded',
          backgroundColor: AppColors.infoContainer,
          textColor: AppColors.infoText,
        );
      default:
        return CustomStatusBadge.fromStatus(status);
    }
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return '—';
    final m = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][dt.month - 1];
    final day = dt.day.toString().padLeft(2, '0');
    final year = dt.year;
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$m $day, $year, $hour:$minute $period';
  }
}
