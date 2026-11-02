import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Data model representing a single FAQ item in [CustomFaqSection].
class CustomFaqItemData {
  const CustomFaqItemData({
    required this.question,
    required this.answer,
    this.isOpen = false,
    this.onToggle,
    this.trailing,
    this.customAnswerWidget,
  });

  /// The question headline.
  final String question;

  /// The answer content text.
  final String answer;

  /// Whether this FAQ item is currently expanded.
  final bool isOpen;

  /// Callback when user taps to toggle this FAQ item.
  final VoidCallback? onToggle;

  /// Optional custom trailing widget replacing the default rotating chevron.
  final Widget? trailing;

  /// Optional custom answer widget replacing the default plain text.
  final Widget? customAnswerWidget;
}

/// A reusable, full-width expandable FAQ card item.
///
/// Can be used independently or as an item within [CustomFaqSection].
class CustomFaqItem extends StatelessWidget {
  const CustomFaqItem({
    super.key,
    required this.question,
    this.answer,
    this.customAnswer,
    this.isOpen = false,
    this.onToggle,
    this.trailing,
    this.backgroundColor,
    this.hoverColor,
    this.borderColor,
    this.borderRadius,
    this.headerPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 18,
    ),
    this.answerPadding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
    this.questionStyle,
    this.answerStyle,
    this.iconSize = 16,
    this.iconColor,
    this.duration = const Duration(milliseconds: 200),
  });

  /// Factory constructor to build a [CustomFaqItem] from a [CustomFaqItemData] model.
  factory CustomFaqItem.fromData(
    CustomFaqItemData data, {
    Key? key,
    Color? backgroundColor,
    Color? hoverColor,
    Color? borderColor,
    BorderRadius? borderRadius,
    EdgeInsetsGeometry? headerPadding,
    EdgeInsetsGeometry? answerPadding,
    TextStyle? questionStyle,
    TextStyle? answerStyle,
    double iconSize = 16,
    Color? iconColor,
    Duration duration = const Duration(milliseconds: 200),
  }) {
    return CustomFaqItem(
      key: key,
      question: data.question,
      answer: data.answer,
      customAnswer: data.customAnswerWidget,
      isOpen: data.isOpen,
      onToggle: data.onToggle,
      trailing: data.trailing,
      backgroundColor: backgroundColor,
      hoverColor: hoverColor,
      borderColor: borderColor,
      borderRadius: borderRadius,
      headerPadding:
          headerPadding ??
          const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      answerPadding: answerPadding ?? const EdgeInsets.fromLTRB(20, 0, 20, 20),
      questionStyle: questionStyle,
      answerStyle: answerStyle,
      iconSize: iconSize,
      iconColor: iconColor,
      duration: duration,
    );
  }

  /// The FAQ question headline text.
  final String question;

  /// The FAQ answer body text.
  final String? answer;

  /// Optional custom widget replacing the text [answer].
  final Widget? customAnswer;

  /// Whether the accordion item is currently open/expanded.
  final bool isOpen;

  /// Callback when user taps the item header.
  final VoidCallback? onToggle;

  /// Optional trailing widget. If null, a rotating chevron icon is displayed.
  final Widget? trailing;

  /// Card surface color. Defaults to [ThemeData.colorScheme.surface].
  final Color? backgroundColor;

  /// Hover highlight color for the header row. Defaults to [ThemeData.hoverColor].
  final Color? hoverColor;

  /// Outline border color. Defaults to [ThemeData.colorScheme.outline].
  final Color? borderColor;

  /// Corner radius of the card. Defaults to [AppRadius.card].
  final BorderRadius? borderRadius;

  /// Padding around the header question row.
  final EdgeInsetsGeometry headerPadding;

  /// Padding around the expanded answer body.
  final EdgeInsetsGeometry answerPadding;

  /// Text style for the question headline.
  final TextStyle? questionStyle;

  /// Text style for the answer body.
  final TextStyle? answerStyle;

  /// Size of the expand/collapse chevron icon.
  final double iconSize;

  /// Color of the chevron icon.
  final Color? iconColor;

  /// Animation duration for the rotating chevron and expand transition.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBgColor = backgroundColor ?? theme.colorScheme.surface;
    final effectiveHoverColor = hoverColor ?? theme.hoverColor;
    final effectiveBorderColor = borderColor ?? theme.colorScheme.outline;
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.card);
    final effectiveIconColor = iconColor ?? AppColors.textPrimaryLight;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: effectiveBgColor,
        border: Border.all(color: effectiveBorderColor),
        borderRadius: effectiveRadius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            hoverColor: effectiveHoverColor,
            child: Padding(
              padding: headerPadding,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style:
                          questionStyle ??
                          AppTypography.r14.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimaryLight,
                          ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  trailing ??
                      AnimatedRotation(
                        turns: isOpen ? 0.5 : 0.0,
                        duration: duration,
                        child: Icon(
                          LucideIcons.chevronDown,
                          size: iconSize,
                          color: effectiveIconColor,
                        ),
                      ),
                ],
              ),
            ),
          ),
          if (isOpen)
            Padding(
              padding: answerPadding,
              child:
                  customAnswer ??
                  Text(
                    answer ?? '',
                    style:
                        answerStyle ??
                        AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                          height: 1.7,
                        ),
                  ),
            ),
        ],
      ),
    );
  }
}

/// A clean-code, full-width FAQ Section widget.
///
/// Features:
/// - Full-width layout by default (spanning parent width).
/// - Optional header title and subtitle with custom styling or widget overrides.
/// - Flexible content: accepts either a list of [CustomFaqItemData] models via [items],
///   or pre-built custom widgets via [children].
/// - Zero hardcoded theme colors, adhering to [clean_code.mdc].
class CustomFaqSection extends StatelessWidget {
  const CustomFaqSection({
    super.key,
    this.title = 'Frequently Asked Questions',
    this.titleWidget,
    this.subtitle,
    this.subtitleWidget,
    this.titleStyle,
    this.subtitleStyle,
    this.items,
    this.children,
    this.itemSpacing = 12.0,
    this.headerSpacing = 20.0,
    this.padding = EdgeInsets.zero,
    this.maxWidth,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.headerCrossAxisAlignment = CrossAxisAlignment.center,
  }) : assert(
         items != null || children != null,
         'Either items or children must be provided',
       );

  /// Title text string (defaults to 'Frequently Asked Questions'). Set to null to omit.
  final String? title;

  /// Custom title widget override.
  final Widget? titleWidget;

  /// Subtitle text string. Set to null to omit.
  final String? subtitle;

  /// Custom subtitle widget override.
  final Widget? subtitleWidget;

  /// Custom typography style for [title].
  final TextStyle? titleStyle;

  /// Custom typography style for [subtitle].
  final TextStyle? subtitleStyle;

  /// List of FAQ item data objects to automatically build [CustomFaqItem] widgets.
  final List<CustomFaqItemData>? items;

  /// Explicit list of children widgets (e.g. [CustomFaqItem]).
  final List<Widget>? children;

  /// Vertical gap between consecutive FAQ items.
  final double itemSpacing;

  /// Vertical gap between header and FAQ list.
  final double headerSpacing;

  /// Outer padding for the entire FAQ section.
  final EdgeInsetsGeometry padding;

  /// Optional maximum width constraint. When null (the default), expands full width.
  final double? maxWidth;

  /// Cross-axis alignment for the FAQ list items (defaults to [CrossAxisAlignment.stretch]).
  final CrossAxisAlignment crossAxisAlignment;

  /// Cross-axis alignment for the header title/subtitle (defaults to [CrossAxisAlignment.center]).
  final CrossAxisAlignment headerCrossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (titleWidget != null ||
            title != null ||
            subtitleWidget != null ||
            subtitle != null) ...[
          _buildHeader(context),
          SizedBox(height: headerSpacing),
        ],
        _buildList(context),
      ],
    );

    if (maxWidth != null) {
      content = Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth!),
          child: content,
        ),
      );
    } else {
      content = SizedBox(width: double.infinity, child: content);
    }

    if (padding != EdgeInsets.zero) {
      content = Padding(padding: padding, child: content);
    }

    return content;
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: headerCrossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (titleWidget != null)
          titleWidget!
        else if (title != null)
          Text(
            title!,
            textAlign: headerCrossAxisAlignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.start,
            style:
                titleStyle ??
                AppTypography.h2.copyWith(
                  fontSize: AppScale.font(26),
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimaryLight,
                ),
          ),
        if (subtitleWidget != null) ...[
          const SizedBox(height: 6),
          subtitleWidget!,
        ] else if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: headerCrossAxisAlignment == CrossAxisAlignment.center
                ? TextAlign.center
                : TextAlign.start,
            style:
                subtitleStyle ??
                AppTypography.r14.copyWith(color: AppColors.textSecondaryLight),
          ),
        ],
      ],
    );
  }

  Widget _buildList(BuildContext context) {
    final listItems =
        children ??
        items!.map((item) {
          return CustomFaqItem.fromData(item);
        }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(listItems.length, (index) {
        final isLast = index == listItems.length - 1;
        final widget = listItems[index];

        if (isLast) {
          return widget;
        }

        return Padding(
          padding: EdgeInsets.only(bottom: itemSpacing),
          child: widget,
        );
      }),
    );
  }
}
