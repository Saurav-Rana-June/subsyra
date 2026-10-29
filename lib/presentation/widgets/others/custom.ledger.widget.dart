import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Data model representing an individual line item inside [CustomLedgerWidget].
class CustomLedgerLineItem {
  const CustomLedgerLineItem({
    required this.title,
    required this.amount,
    this.subtitle,
    this.leading,
    this.titleWidget,
    this.subtitleWidget,
    this.amountWidget,
    this.titleStyle,
    this.subtitleStyle,
    this.amountStyle,
    this.isEmphasized = false,
  });

  /// The primary item name or charge description (e.g. "Enterprise Plan (monthly)").
  final String title;

  /// The formatted price or line item charge (e.g. "₹4,999.00").
  final String amount;

  /// Optional sub-label or billing date range (e.g. "10.09.2026 – 10.10.2026").
  final String? subtitle;

  /// Optional leading icon or avatar widget.
  final Widget? leading;

  /// Complete widget override for the title.
  final Widget? titleWidget;

  /// Complete widget override for the subtitle.
  final Widget? subtitleWidget;

  /// Complete widget override for the amount.
  final Widget? amountWidget;

  /// Custom typography for [title].
  final TextStyle? titleStyle;

  /// Custom typography for [subtitle].
  final TextStyle? subtitleStyle;

  /// Custom typography for [amount].
  final TextStyle? amountStyle;

  /// Whether this line item should have bold or highlighted emphasis.
  final bool isEmphasized;
}

/// Data model representing a subtotal, tax, discount, or total summary entry in [CustomLedgerWidget].
class CustomLedgerSummaryRow {
  const CustomLedgerSummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.isDiscount = false,
    this.labelStyle,
    this.valueStyle,
    this.customRow,
  });

  /// Display text for the summary entry (e.g. "Subtotal", "GST (18%)", "Total").
  final String label;

  /// Formatted price or currency amount (e.g. "₹4,999.00", "-₹500.00").
  final String value;

  /// Whether this row represents the grand total (renders bold, prominent typography).
  final bool isTotal;

  /// Whether this row is a discount or credit deduction (can use accent or green color).
  final bool isDiscount;

  /// Custom typography for [label].
  final TextStyle? labelStyle;

  /// Custom typography for [value].
  final TextStyle? valueStyle;

  /// Complete row widget override.
  final Widget? customRow;
}

/// A modern, responsive, and completely customizable ledger breakdown card for Subsyra.
///
/// Encapsulates tabular billing breakdowns with:
/// - Light header track ("Description" vs "Amount") with customizable labels.
/// - Line items slot with multi-line description, date ranges, and prices.
/// - Summary calculations section (Subtotal, Taxes, Discounts, Total).
/// - Configurable borders, rounded corners, paddings, and background colors.
/// - Integrated with Subsyra's design tokens ([AppColors], [AppTypography], [AppRadius]).
class CustomLedgerWidget extends StatelessWidget {
  const CustomLedgerWidget({
    super.key,
    required this.items,
    this.summaryRows = const [],
    this.descriptionHeaderLabel = 'Description',
    this.amountHeaderLabel = 'Amount',
    this.showHeader = true,
    this.customHeader,
    this.customSummary,
    this.footer,
    this.backgroundColor,
    this.headerBackgroundColor,
    this.summaryBackgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius,
    this.boxShadow,
    this.clipBehavior = Clip.antiAlias,
    this.headerPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.itemPadding = const EdgeInsets.all(16),
    this.summaryPadding = const EdgeInsets.all(16),
    this.footerPadding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.showItemDividers = true,
    this.itemDividerColor,
    this.showSummaryDivider = true,
    this.summaryDividerColor,
    this.totalDividerHeight = 20.0,
    this.headerTextStyle,
  });

  /// The list of invoice or transaction line items.
  final List<CustomLedgerLineItem> items;

  /// Summary calculations list (e.g. subtotal, GST, grand total).
  final List<CustomLedgerSummaryRow> summaryRows;

  /// Column title for the description header (default: "Description").
  final String descriptionHeaderLabel;

  /// Column title for the amount header (default: "Amount").
  final String amountHeaderLabel;

  /// Whether to display the top header bar.
  final bool showHeader;

  /// Complete override for the header widget.
  final Widget? customHeader;

  /// Complete override for the summary breakdown section.
  final Widget? customSummary;

  /// Optional footer widget rendered inside the ledger card at the bottom.
  final Widget? footer;

  /// Card surface background color (defaults to `theme.colorScheme.surface`).
  final Color? backgroundColor;

  /// Header track background color (defaults to `AppColors.lightInputBackground`).
  final Color? headerBackgroundColor;

  /// Summary section background color (defaults to transparent).
  final Color? summaryBackgroundColor;

  /// Outer outline border color (defaults to `AppColors.lightBorder`).
  final Color? borderColor;

  /// Outer outline border width (defaults to 1.0).
  final double borderWidth;

  /// Corner radius of the ledger card (defaults to 12.0).
  final BorderRadius? borderRadius;

  /// Card drop shadows.
  final List<BoxShadow>? boxShadow;

  /// Card clipping behavior (defaults to [Clip.antiAlias]).
  final Clip clipBehavior;

  /// Padding inside the header bar.
  final EdgeInsetsGeometry headerPadding;

  /// Padding for each line item row.
  final EdgeInsetsGeometry itemPadding;

  /// Padding for the summary calculation section.
  final EdgeInsetsGeometry summaryPadding;

  /// Padding for the optional [footer] slot.
  final EdgeInsetsGeometry footerPadding;

  /// Whether to render a horizontal divider between line items.
  final bool showItemDividers;

  /// Divider color between line items.
  final Color? itemDividerColor;

  /// Whether to render a divider between the items section and summary section.
  final bool showSummaryDivider;

  /// Divider color between line items and summary.
  final Color? summaryDividerColor;

  /// Height of the divider placed before the grand total row.
  final double totalDividerHeight;

  /// Custom typography for the header labels.
  final TextStyle? headerTextStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBg = backgroundColor ?? theme.colorScheme.surface;
    final cardBorder = borderColor ?? AppColors.lightBorder;
    final cardRadius = borderRadius ?? BorderRadius.circular(AppRadius.input);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: cardBorder, width: borderWidth),
        borderRadius: cardRadius,
        boxShadow: boxShadow,
      ),
      clipBehavior: clipBehavior,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Header Bar
          if (showHeader) _buildHeader(context),

          // 2. Line Items
          ..._buildLineItems(context),

          // 3. Summary Section
          if (summaryRows.isNotEmpty || customSummary != null)
            _buildSummary(context),

          // 4. Optional Footer
          if (footer != null)
            Padding(
              padding: footerPadding,
              child: footer!,
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (customHeader != null) return customHeader!;

    final headerBg = headerBackgroundColor ?? AppColors.lightInputBackground;
    final labelStyle = headerTextStyle ??
        AppTypography.r12.copyWith(
          color: AppColors.textSecondaryLight,
          fontWeight: FontWeight.w500,
        );

    return Container(
      padding: headerPadding,
      color: headerBg,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(descriptionHeaderLabel, style: labelStyle),
          Text(amountHeaderLabel, style: labelStyle),
        ],
      ),
    );
  }

  List<Widget> _buildLineItems(BuildContext context) {
    final widgets = <Widget>[];
    final dividerColor = itemDividerColor ?? AppColors.lightBorderSubtle;

    for (var i = 0; i < items.length; i++) {
      final item = items[i];

      widgets.add(
        Padding(
          padding: itemPadding,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (item.leading != null) ...[
                item.leading!,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.titleWidget != null)
                      item.titleWidget!
                    else
                      Text(
                        item.title,
                        style: item.titleStyle ??
                            AppTypography.r13.copyWith(
                              fontWeight: item.isEmphasized
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: AppColors.textPrimaryLight,
                            ),
                      ),
                    if (item.subtitleWidget != null) ...[
                      const SizedBox(height: 2),
                      item.subtitleWidget!,
                    ] else if (item.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle!,
                        style: item.subtitleStyle ??
                            AppTypography.r12.copyWith(
                              color: AppColors.textSecondaryLight,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (item.amountWidget != null)
                item.amountWidget!
              else
                Text(
                  item.amount,
                  style: item.amountStyle ??
                      AppTypography.r13.copyWith(
                        fontWeight: item.isEmphasized
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: AppColors.textPrimaryLight,
                      ),
                ),
            ],
          ),
        ),
      );

      if (showItemDividers && i < items.length - 1) {
        widgets.add(
          Divider(
            height: 1,
            thickness: 1,
            color: dividerColor,
          ),
        );
      }
    }

    return widgets;
  }

  Widget _buildSummary(BuildContext context) {
    if (customSummary != null) return customSummary!;

    final dividerColor = summaryDividerColor ?? AppColors.lightBorderSubtle;

    return Container(
      padding: summaryPadding,
      color: summaryBackgroundColor,
      decoration: showSummaryDivider
          ? BoxDecoration(
              border: Border(
                top: BorderSide(color: dividerColor),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < summaryRows.length; i++) ...[
            if (summaryRows[i].isTotal && i > 0)
              Divider(
                height: totalDividerHeight,
                color: dividerColor,
              ),
            if (summaryRows[i].customRow != null)
              summaryRows[i].customRow!
            else
              _buildSummaryRow(context, summaryRows[i]),
            if (i < summaryRows.length - 1 && !summaryRows[i + 1].isTotal)
              const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, CustomLedgerSummaryRow row) {
    final isTotal = row.isTotal;

    final defaultLabelStyle = isTotal
        ? AppTypography.r14.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryLight,
          )
        : AppTypography.r13.copyWith(
            color: AppColors.textSecondaryLight,
          );

    final defaultValueStyle = isTotal
        ? AppTypography.h3.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimaryLight,
          )
        : AppTypography.r13.copyWith(
            fontWeight: FontWeight.w500,
            color: row.isDiscount
                ? AppColors.successText
                : AppColors.textPrimaryLight,
          );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(row.label, style: row.labelStyle ?? defaultLabelStyle),
        Text(row.value, style: row.valueStyle ?? defaultValueStyle),
      ],
    );
  }
}

