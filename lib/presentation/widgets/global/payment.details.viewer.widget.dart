import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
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

  String get dateFormatted => AppDateFormat.formatDate(createdAt);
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
    this.plan,
    this.invoice,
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
  final String? plan;
  final String? invoice;
  final String? failureReason;
  final double refundedAmount;
  final List<PaymentDetailsRefundItem> refunds;
  final String gatewayName;
  final Map<String, String>? metadataDetails;

  double get remainingRefundable =>
      (amount - refundedAmount).clamp(0.0, double.infinity);

  bool get canRefund =>
      (status.toUpperCase() == 'SUCCESS' ||
          status.toUpperCase() == 'PARTIALLY_REFUNDED' ||
          status.toUpperCase() == 'PARTIALLY REFUNDED') &&
      remainingRefundable > 0.01;

  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';
  String get refundedFormatted => '₹${refundedAmount.toStringAsFixed(2)}';
  String get remainingFormatted => '₹${remainingRefundable.toStringAsFixed(2)}';

  String get dateFormatted => AppDateFormat.formatDate(createdAt);
}

/// Global, reusable payment diagnostic and ledger viewer drawer component.
///
/// Designed in accordance with Subsyra's Payment drawer specification:
/// - Header with payment reference ID, copy-to-clipboard button, uppercase status pill, and close action.
/// - Bordered Amount Summary Card with gross amount, currency, formatted date, and subscriber name.
/// - 3-Tile Balance Row: Total paid, Refunded, and Refundable.
/// - Conditional Gateway Failure alert banner with diagnostic error message.
/// - Bordered Gateway Details card (Provider, Order ID, Payment ID, Created).
/// - Linked records card (Subscription with plan, and Invoice reference).
/// - Itemized Refund History ledger or dashed empty state placeholder.
/// - Pinned 48px action footer: 'Download Receipt' and 'Issue Refund'.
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
    this.plan,
    this.invoice,
    this.failureReason,
    this.refundedAmount,
    this.refunds,
    this.gatewayName,
    this.metadataDetails,
    this.onClose,
    this.onIssueRefund,
    this.onDownloadReceipt,
    this.onRetryPayment,
    this.width = 520.0,
    this.useRootOverlay = true,
  });

  /// Optional bundled data model. If supplied, its fields are used as defaults.
  final PaymentDetailsViewerData? data;

  /// Transaction reference identifier (e.g. `PAY-8921`).
  final String? paymentId;

  /// Provider gateway payment identifier (e.g. `pay_Pkx1cDq8Zr`).
  final String? providerPaymentId;

  /// Provider gateway order identifier (e.g. `order_Pkx0aBn3Wm`).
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

  /// Payment method label (e.g. `Credit Card`, `UPI`, `Net Banking`).
  final String? method;

  /// Payment method icon.
  final IconData? methodIcon;

  /// Transaction status string (`SUCCESS`, `PENDING`, `CREATED`, `FAILED`, `REFUNDED`, `PARTIALLY_REFUNDED`).
  final String? status;

  /// Creation timestamp.
  final DateTime? createdAt;

  /// Associated subscription plan name (e.g. `Enterprise Plan`, `Growth Plan`).
  final String? plan;

  /// Associated invoice reference (e.g. `INV-202610-1042`).
  final String? invoice;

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

  /// Drawer width constraint (defaults to 520.0).
  final double width;

  /// Whether to hoist the drawer into the root [Overlay]. Defaults to `true`.
  final bool useRootOverlay;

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
      width: 520.0,
      builder: (ctx, close) => PaymentDetailsViewerWidget(
        data: data,
        onClose: close,
        onIssueRefund: onIssueRefund,
        onDownloadReceipt: onDownloadReceipt,
        onRetryPayment: onRetryPayment,
        useRootOverlay: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveId = paymentId ?? data?.id ?? 'PAY-0000';
    final effectivePayRef = providerPaymentId?.isNotEmpty == true
        ? providerPaymentId!
        : (data?.providerPaymentId.isNotEmpty == true
              ? data!.providerPaymentId
              : effectiveId);
    final effectiveOrderId = providerOrderId ?? data?.providerOrderId ?? '—';
    final effectiveSubId = subscriptionId ?? data?.subscriptionId ?? 'SUB-1001';
    final effectivePlan = plan ?? data?.plan ?? 'Growth Plan';
    final effectiveInvoice =
        invoice ??
        data?.invoice ??
        'INV-${effectiveId.replaceAll('PAY-', '202610-')}';

    final effectiveStatus = (status ?? data?.status ?? 'SUCCESS').toUpperCase();
    final effectiveAmount = amount ?? data?.amount ?? 0.0;
    final effectiveRefunded = refundedAmount ?? data?.refundedAmount ?? 0.0;
    final effectiveRemaining = (effectiveAmount - effectiveRefunded).clamp(
      0.0,
      double.infinity,
    );
    final effectiveCustomerName =
        customerName ?? data?.customerName ?? 'Customer';
    final effectiveGatewayName = gatewayName ?? data?.gatewayName ?? 'Razorpay';
    final effectiveFailure = failureReason ?? data?.failureReason;
    final effectiveRefunds = refunds ?? data?.refunds ?? const [];
    final effectiveCurrency = currency ?? data?.currency ?? 'INR';

    final effectiveDateFormatted = AppDateFormat.formatDate(
      createdAt ?? data?.createdAt,
    );

    final canRefund =
        (effectiveStatus == 'SUCCESS' ||
            effectiveStatus == 'PARTIALLY_REFUNDED' ||
            effectiveStatus == 'PARTIALLY REFUNDED') &&
        effectiveRemaining > 0.01;
    final isFailed = effectiveStatus == 'FAILED';

    return CustomDrawerWidget(
      width: width,
      isScrollable: true,
      showCloseButton: false,
      useRootOverlay: useRootOverlay,
      onClose: onClose ?? () {},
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          effectivePayRef,
                          style: AppTypography.h3.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryLight,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: effectivePayRef),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Payment ID copied to clipboard'),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.lightInputBackground,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            LucideIcons.copy,
                            size: 15,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildStatusBadge(effectiveStatus),
                ],
              ),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: onClose ?? () => Navigator.of(context).maybePop(),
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
              text: 'Download Receipt',
              height: 48,
              onPressed: onDownloadReceipt,
            ),
          ),
          if (canRefund && onIssueRefund != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: CustomPrimaryButton(
                text: 'Issue Refund',
                iconData: LucideIcons.rotateCcw,
                height: 48,
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.lightSurface,
                onPressed: onIssueRefund,
              ),
            ),
          ],
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Amount Summary Card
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
                  '₹${effectiveAmount.toStringAsFixed(2)}',
                  style: AppTypography.h1.copyWith(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$effectiveCurrency · $effectiveDateFormatted · $effectiveCustomerName',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 2. Balance 3-Tile Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightInputBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total paid',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${effectiveAmount.toStringAsFixed(2)}',
                        style: AppTypography.r13.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightInputBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Refunded',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        effectiveRefunded > 0
                            ? '−₹${effectiveRefunded.toStringAsFixed(2)}'
                            : '₹0.00',
                        style: AppTypography.r13.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightInputBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Refundable',
                        style: AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₹${effectiveRemaining.toStringAsFixed(2)}',
                        style: AppTypography.r13.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3. Failure Reason Banner (if declined or failed)
          if (isFailed ||
              (effectiveFailure != null && effectiveFailure.isNotEmpty)) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.dangerContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.alertTriangle,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Payment failed',
                          style: AppTypography.r13.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.dangerText,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          effectiveFailure ?? 'Card declined by issuing bank.',
                          style: AppTypography.r13.copyWith(
                            color: AppColors.dangerText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 4. Gateway Details Box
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
                  'Gateway details',
                  style: AppTypography.r13.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 12),
                _buildDiagnosticRow(
                  'Provider',
                  effectiveGatewayName.toUpperCase(),
                ),
                const SizedBox(height: 10),
                _buildDiagnosticRow('Order ID', effectiveOrderId),
                const SizedBox(height: 10),
                _buildDiagnosticRow(
                  'Payment ID',
                  effectivePayRef.isNotEmpty ? effectivePayRef : '—',
                ),
                const SizedBox(height: 10),
                _buildDiagnosticRow('Created', effectiveDateFormatted),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Linked Records Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subscription',
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        '$effectiveSubId · $effectivePlan',
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimaryLight,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Invoice',
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        effectiveInvoice,
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimaryLight,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 6. Refund History Section
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Refund history',
                style: AppTypography.r13.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 12),
              if (effectiveRefunds.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.lightBorder),
                  ),
                  child: Text(
                    'No refunds have been issued for this payment.',
                    style: AppTypography.r13.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                )
              else
                for (final f in effectiveRefunds) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              f.amountFormatted,
                              style: AppTypography.r13.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                            _buildRefundBadge(f.status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${f.providerRefundId} · ${AppDateFormat.formatDate(f.createdAt)}',
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          f.reason,
                          style: AppTypography.r12.copyWith(
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiagnosticRow(String label, String value) {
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
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.r13.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryLight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRefundBadge(String status) {
    final s = status.toUpperCase();
    if (s == 'PROCESSED' || s == 'SUCCESS') {
      return CustomStatusBadge(
        label: 'PROCESSED',
        backgroundColor: AppColors.successContainer,
        textColor: AppColors.successText,
        fontSize: 11,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        borderRadius: BorderRadius.circular(6),
      );
    }
    if (s == 'PENDING') {
      return CustomStatusBadge(
        label: 'PENDING',
        backgroundColor: AppColors.warningContainer,
        textColor: AppColors.warningText,
        fontSize: 11,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        borderRadius: BorderRadius.circular(6),
      );
    }
    return CustomStatusBadge(
      label: s,
      backgroundColor: AppColors.dangerContainer,
      textColor: AppColors.dangerText,
      fontSize: 11,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      borderRadius: BorderRadius.circular(6),
    );
  }

  Widget _buildStatusBadge(String status) {
    final s = status.toUpperCase();
    switch (s) {
      case 'SUCCESS':
        return CustomStatusBadge(
          label: 'SUCCESS',
          backgroundColor: AppColors.successContainer,
          textColor: AppColors.successText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'PENDING':
        return CustomStatusBadge(
          label: 'PENDING',
          backgroundColor: AppColors.warningContainer,
          textColor: AppColors.warningText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'CREATED':
        return CustomStatusBadge(
          label: 'CREATED',
          backgroundColor: AppColors.lightSurface,
          textColor: AppColors.textPrimaryLight,
          border: Border.all(color: AppColors.lightBorder),
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'FAILED':
        return CustomStatusBadge(
          label: 'FAILED',
          backgroundColor: AppColors.dangerContainer,
          textColor: AppColors.dangerText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'PARTIALLY_REFUNDED':
      case 'PARTIALLY REFUNDED':
        return CustomStatusBadge(
          label: 'PARTIALLY REFUNDED',
          backgroundColor: AppColors.infoContainer,
          textColor: AppColors.infoText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      case 'REFUNDED':
        return CustomStatusBadge(
          label: 'REFUNDED',
          backgroundColor: AppColors.badgeDarkBackground,
          textColor: AppColors.badgeDarkText,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
      default:
        return CustomStatusBadge(
          label: s,
          backgroundColor: AppColors.lightInputBackground,
          textColor: AppColors.textPrimaryLight,
          fontSize: 11,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          borderRadius: BorderRadius.circular(6),
        );
    }
  }
}
