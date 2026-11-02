import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Data details for the payment transaction being refunded.
class RefundPaymentDetails {
  const RefundPaymentDetails({
    required this.paymentId,
    required this.method,
    required this.amount,
    this.refundedAmount = 0.0,
    this.orderId,
  });

  /// Payment or gateway reference ID (e.g. `pay_N098abc`).
  final String paymentId;

  /// Payment method label (e.g. `Credit Card (ending 4242)`, `UPI / GPay`).
  final String method;

  /// Gross amount paid in currency units (e.g. ₹4,999.00).
  final double amount;

  /// Existing cumulative refunded amount (defaults to 0.0).
  final double refundedAmount;

  /// Associated order reference identifier.
  final String? orderId;

  /// Remaining balance eligible for a refund.
  double get remainingRefundable =>
      (amount - refundedAmount).clamp(0.0, double.infinity);

  /// Whether any refundable balance remains.
  bool get canRefund => remainingRefundable > 0.001;

  /// Formatted gross amount (e.g. `₹4999.00`).
  String get amountFormatted => '₹${amount.toStringAsFixed(2)}';

  /// Formatted previously refunded amount (e.g. `₹0.00`).
  String get refundedFormatted => '₹${refundedAmount.toStringAsFixed(2)}';
}

/// The result payload emitted when a refund is confirmed.
class RefundResult {
  const RefundResult({
    required this.amount,
    required this.isFull,
    required this.reason,
  });

  /// The amount to refund in this operation.
  final double amount;

  /// Whether this was a full refund (`true`) or partial refund (`false`).
  final bool isFull;

  /// User-specified justification or notes.
  final String reason;
}

/// Global, reusable Issue Refund modal dialog component.
///
/// Built on top of [CustomModalWidget], [CustomTextField], [CustomPrimaryButton],
/// and [CustomOutlinedButton].
///
/// Features:
/// - Balance breakdown card: Amount paid, Already refunded, Refundable balance.
/// - Segmented control: Full refund vs Partial refund.
/// - Dynamic input validation preventing negative or over-limit refund amounts.
/// - Optional reason note textarea.
/// - Can be used declaratively in a [Stack] as an overlay (`isOverlay: true`, default)
///   or presented imperatively via [IssueRefundModalWidget.show].
class IssueRefundModalWidget extends StatefulWidget {
  const IssueRefundModalWidget({
    super.key,
    this.payment,
    this.paymentId,
    this.paymentMethod,
    this.amount,
    this.refundedAmount,
    this.onClose,
    this.onConfirm,
    this.amountController,
    this.reasonController,
    this.isOverlay = true,
  });

  /// Payment model containing transaction metadata.
  final RefundPaymentDetails? payment;

  /// Identifier of the payment (e.g. `pay_91823`).
  final String? paymentId;

  /// Payment method description (e.g. `Credit Card · Visa 4242`).
  final String? paymentMethod;

  /// Total transaction amount.
  final double? amount;

  /// Prior refunded amount, if any.
  final double? refundedAmount;

  /// Callback when user dismisses the dialog without completing.
  final VoidCallback? onClose;

  /// Callback when user validates and confirms the refund.
  final ValueChanged<RefundResult>? onConfirm;

  /// Optional external controller for the refund amount input.
  final TextEditingController? amountController;

  /// Optional external controller for the refund reason input.
  final TextEditingController? reasonController;

  /// Whether this modal is positioned as a full overlay in a [Stack].
  final bool isOverlay;

  /// Presents the refund modal as an animated dialog route and returns the [RefundResult].
  static Future<RefundResult?> show({
    required BuildContext context,
    RefundPaymentDetails? payment,
    String? paymentId,
    String? paymentMethod,
    double? amount,
    double refundedAmount = 0.0,
  }) {
    RefundResult? result;

    return CustomModalWidget.show<RefundResult>(
      context: context,
      builder: (ctx, close) {
        return IssueRefundModalWidget(
          payment: payment,
          paymentId: paymentId,
          paymentMethod: paymentMethod,
          amount: amount,
          refundedAmount: refundedAmount,
          isOverlay: false,
          onClose: close,
          onConfirm: (res) {
            result = res;
            close();
          },
        );
      },
    ).then((_) => result);
  }

  @override
  State<IssueRefundModalWidget> createState() => _IssueRefundModalWidgetState();
}

class _IssueRefundModalWidgetState extends State<IssueRefundModalWidget> {
  late final TextEditingController _amountController;
  late final TextEditingController _reasonController;
  bool _ownsAmountController = false;
  bool _ownsReasonController = false;

  bool _isFull = true;
  String _errorText = '';

  RefundPaymentDetails get _details {
    if (widget.payment != null) return widget.payment!;
    return RefundPaymentDetails(
      paymentId: widget.paymentId ?? 'PAY-UNKNOWN',
      method: widget.paymentMethod ?? 'Credit Card',
      amount: widget.amount ?? 0.0,
      refundedAmount: widget.refundedAmount ?? 0.0,
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.amountController != null) {
      _amountController = widget.amountController!;
    } else {
      _amountController = TextEditingController();
      _ownsAmountController = true;
    }

    if (widget.reasonController != null) {
      _reasonController = widget.reasonController!;
    } else {
      _reasonController = TextEditingController();
      _ownsReasonController = true;
    }

    // Set initial full amount
    _amountController.text = _details.remainingRefundable.toStringAsFixed(2);
  }

  @override
  void dispose() {
    if (_ownsAmountController) _amountController.dispose();
    if (_ownsReasonController) _reasonController.dispose();
    super.dispose();
  }

  void _selectRefundType(bool isFull) {
    setState(() {
      _isFull = isFull;
      _errorText = '';
      if (isFull) {
        _amountController.text = _details.remainingRefundable.toStringAsFixed(
          2,
        );
      } else {
        _amountController.clear();
      }
    });
  }

  void _handleConfirm() {
    final maxRefundable = _details.remainingRefundable;
    final parsed = _isFull
        ? maxRefundable
        : double.tryParse(_amountController.text.trim()) ?? 0.0;

    if (!_isFull) {
      if (parsed <= 0) {
        setState(() {
          _errorText = 'Enter an amount greater than ₹0.00.';
        });
        return;
      }
      if (parsed > maxRefundable + 0.001) {
        setState(() {
          _errorText =
              'Amount can’t exceed the refundable balance of ₹${maxRefundable.toStringAsFixed(2)}.';
        });
        return;
      }
    }

    setState(() {
      _errorText = '';
    });

    final result = RefundResult(
      amount: parsed,
      isFull: _isFull,
      reason: _reasonController.text.trim(),
    );

    widget.onConfirm?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final details = _details;

    return CustomModalWidget(
      title: 'Issue refund',
      subtitle: '${details.paymentId} · ${details.method}',
      maxWidth: 480,
      isOverlay: widget.isOverlay,
      onClose: widget.onClose,
      footer: Row(
        children: [
          Expanded(
            child: CustomOutlinedButton(
              text: 'Cancel',
              height: 48,
              onPressed: widget.onClose,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CustomPrimaryButton(
              text: 'Issue Refund',
              height: 48,
              backgroundColor: AppColors.primaryDark,
              foregroundColor: AppColors.lightSurface,
              onPressed: _handleConfirm,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Balance summary card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Amount paid',
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      details.amountFormatted,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Already refunded',
                      style: AppTypography.r13.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Text(
                      details.refundedFormatted,
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Refundable balance',
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '₹${details.remainingRefundable.toStringAsFixed(2)}',
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Full vs Partial segment switch
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.lightInputBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _selectRefundType(true),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: _isFull
                            ? AppColors.primaryDark
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Full refund',
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: _isFull
                              ? AppColors.lightSurface
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _selectRefundType(false),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: !_isFull
                            ? AppColors.primaryDark
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Partial refund',
                        style: AppTypography.r13.copyWith(
                          fontWeight: FontWeight.w500,
                          color: !_isFull
                              ? AppColors.lightSurface
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Refund Amount input
          CustomTextField(
            controller: _amountController,
            label: 'Refund amount (₹)',
            enabled: !_isFull,
            fillColor: AppColors.lightInputBackground,
          ),
          if (_errorText.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              _errorText,
              style: AppTypography.r12.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 16),

          // Reason input
          CustomTextField(
            controller: _reasonController,
            label: 'Reason',
            hintText: 'Why is this refund being issued?',
            maxLines: 3,
            fillColor: AppColors.lightInputBackground,
          ),
        ],
      ),
    );
  }
}
