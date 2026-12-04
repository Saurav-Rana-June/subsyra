import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/infrastructure/utils/utils.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Structured data model representing an invoice for display in [InvoiceViewerWidget].
class InvoiceViewerData {
  const InvoiceViewerData({
    required this.number,
    this.status = 'PAID',
    this.statusBackgroundColor,
    this.statusForegroundColor,
    this.statusBorder,
    required this.billedToName,
    this.billedToEmail,
    this.issuedDate,
    this.dueDate,
    this.lineItems = const [],
    this.summaryRows = const [],
    this.paidLabel,
  });

  /// Invoice reference identifier (e.g. `INV-2026-0187`).
  final String number;

  /// Billing status label (e.g. `PAID`, `OPEN`, `DRAFT`, `UNCOLLECTIBLE`).
  final String status;

  /// Status badge background color.
  final Color? statusBackgroundColor;

  /// Status badge text color.
  final Color? statusForegroundColor;

  /// Status badge border side.
  final BorderSide? statusBorder;

  /// Name of customer or entity billed.
  final String billedToName;

  /// Email address of customer or entity billed.
  final String? billedToEmail;

  /// Date the invoice was issued (e.g. `12.01.2026`).
  final String? issuedDate;

  /// Due date for payment (e.g. `12.01.2026`).
  final String? dueDate;

  /// Itemized ledger lines displayed inside [CustomLedgerWidget].
  final List<CustomLedgerLineItem> lineItems;

  /// Subtotal, tax, and total summary rows for the ledger card.
  final List<CustomLedgerSummaryRow> summaryRows;

  /// Payment receipt or note text beneath the ledger card.
  final String? paidLabel;
}

/// Global, reusable invoice viewer drawer component.
///
/// Wraps [CustomDrawerWidget] and [CustomLedgerWidget] to display a complete,
/// pixel-perfect invoice breakdown adhering to Subsyra billing design standards.
///
/// Features:
/// - Header with invoice number and color-coded [CustomStatusBadge].
/// - Customer metadata wrap (Billed To, Issued Date, Due Date).
/// - Centralized [CustomLedgerWidget] showing itemized lines, taxes, and totals.
/// - Paid date/method footnote.
/// - Footer action buttons: 'Print' and 'Download PDF'.
/// - Can be used declaratively in a [Stack] as a drawer overlay (`isOverlay: true`, default)
///   or presented imperatively via [InvoiceViewerWidget.show].
class InvoiceViewerWidget extends StatelessWidget {
  const InvoiceViewerWidget({
    super.key,
    this.data,
    this.invoiceNumber,
    this.status,
    this.statusBackgroundColor,
    this.statusForegroundColor,
    this.statusBorder,
    this.billedToName,
    this.billedToEmail,
    this.issuedDate,
    this.dueDate,
    this.metadataDetails,
    this.lineItems,
    this.summaryRows,
    this.paidLabel,
    this.onClose,
    this.onPrint,
    this.onDownloadPdf,
    this.onMarkAsPaid,
    this.onVoidInvoice,
    this.width = 480.0,
    this.useRootOverlay = true,
  });

  /// Optional bundled data model. If supplied, its fields are used as defaults.
  final InvoiceViewerData? data;

  /// Invoice reference code (e.g. `INV-2026-0187`).
  final String? invoiceNumber;

  /// Status string for badge.
  final String? status;

  /// Status badge background color.
  final Color? statusBackgroundColor;

  /// Status badge text color.
  final Color? statusForegroundColor;

  /// Status badge border side.
  final BorderSide? statusBorder;

  /// Name of the recipient billed.
  final String? billedToName;

  /// Email of the recipient billed.
  final String? billedToEmail;

  /// Invoice creation date string.
  final String? issuedDate;

  /// Due date string.
  final String? dueDate;

  /// Key-value metadata rows (e.g. Billing reason, Subscription ID, Payment).
  final Map<String, String>? metadataDetails;

  /// Itemized line items list.
  final List<CustomLedgerLineItem>? lineItems;

  /// Summary calculation rows (Subtotal, Tax, Total).
  final List<CustomLedgerSummaryRow>? summaryRows;

  /// Payment receipt note.
  final String? paidLabel;

  /// Callback when the close icon or backdrop barrier is tapped.
  final VoidCallback? onClose;

  /// Callback when the Print button is pressed.
  final VoidCallback? onPrint;

  /// Callback when the Download PDF button is pressed.
  final VoidCallback? onDownloadPdf;

  /// Callback when Mark as Paid button is pressed.
  final VoidCallback? onMarkAsPaid;

  /// Callback when Void Invoice button is pressed.
  final VoidCallback? onVoidInvoice;

  /// Drawer width constraint (defaults to 480.0).
  final double width;

  /// Whether to hoist the drawer into the root [Overlay]. Defaults to `true`.
  final bool useRootOverlay;

  /// Displays the invoice viewer as an animated drawer dialog route.
  static Future<T?> show<T>({
    required BuildContext context,
    required InvoiceViewerData data,
    VoidCallback? onPrint,
    VoidCallback? onDownloadPdf,
  }) {
    return CustomDrawerWidget.show<T>(
      context: context,
      width: 480.0,
      builder: (ctx, close) => InvoiceViewerWidget(
        data: data,
        onClose: close,
        onPrint: onPrint,
        onDownloadPdf: onDownloadPdf,
        useRootOverlay: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveNumber = invoiceNumber ?? data?.number ?? 'INV-0000-0000';
    final effectiveStatus = status ?? data?.status ?? 'PAID';
    final effectiveStatusBg =
        statusBackgroundColor ??
        data?.statusBackgroundColor ??
        AppColors.successContainer;
    final effectiveStatusFg =
        statusForegroundColor ??
        data?.statusForegroundColor ??
        AppColors.successText;
    final effectiveStatusBorder = statusBorder ?? data?.statusBorder;

    final effectiveBilledName =
        billedToName ?? data?.billedToName ?? 'Customer';
    final effectiveBilledEmail = billedToEmail ?? data?.billedToEmail;
    final effectiveIssued = issuedDate ?? data?.issuedDate;
    final effectiveDue = dueDate ?? data?.dueDate;
    final effectiveLines = lineItems ?? data?.lineItems ?? const [];
    final effectiveSummary = summaryRows ?? data?.summaryRows ?? const [];
    final effectivePaidLabel = paidLabel ?? data?.paidLabel;

    return CustomDrawerWidget(
      width: width,
      isScrollable: true,
      useRootOverlay: useRootOverlay,
      onClose: onClose ?? () {},
      titleWidget: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            effectiveNumber,
            style: AppTypography.h3.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 8),
          CustomStatusBadge(
            label: effectiveStatus,
            backgroundColor: effectiveStatusBg,
            textColor: effectiveStatusFg,
            border: effectiveStatusBorder != null
                ? Border.fromBorderSide(effectiveStatusBorder)
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onMarkAsPaid != null || onVoidInvoice != null) ...[
            Row(
              children: [
                if (onMarkAsPaid != null)
                  Expanded(
                    child: CustomOutlinedButton(
                      text: 'Mark as Paid',
                      height: 48,
                      onPressed: onMarkAsPaid,
                    ),
                  ),
                if (onMarkAsPaid != null && onVoidInvoice != null)
                  const SizedBox(width: 12),
                if (onVoidInvoice != null)
                  Expanded(
                    child: CustomOutlinedButton(
                      text: 'Void Invoice',
                      height: 48,
                      foregroundColor: AppColors.danger,
                      borderColor: AppColors.lightBorder,
                      onPressed: onVoidInvoice,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: CustomOutlinedButton(
                  text: 'Print',
                  height: 48,
                  onPressed: onPrint,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomPrimaryButton(
                  text: 'Download receipt',
                  height: 48,
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.lightSurface,
                  onPressed: onDownloadPdf,
                ),
              ),
            ],
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Billed To, Issued, Due wrap
          Wrap(
            spacing: 24,
            runSpacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Billed to',
                    style: AppTypography.r12.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    effectiveBilledName,
                    style: AppTypography.r13.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (effectiveBilledEmail != null)
                    Text(
                      effectiveBilledEmail,
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                ],
              ),
              if (effectiveIssued != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Issued',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDateFormat.formatDateFromString(effectiveIssued),
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              if (effectiveDue != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Due',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppDateFormat.formatDateFromString(effectiveDue),
                      style: AppTypography.r13.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Metadata Details Box
          if (metadataDetails != null && metadataDetails!.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lightInputBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: metadataDetails!.entries.map((e) {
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
                        Expanded(
                          child: Text(
                            e.value,
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.r13.copyWith(
                              fontWeight: FontWeight.w500,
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
          ],

          // Ledger Card
          if (effectiveLines.isNotEmpty || effectiveSummary.isNotEmpty) ...[
            CustomLedgerWidget(
              items: effectiveLines,
              summaryRows: effectiveSummary,
            ),
            const SizedBox(height: 12),
          ],

          if (effectivePaidLabel != null)
            Text(
              effectivePaidLabel,
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
              ),
            ),
        ],
      ),
    );
  }
}
