import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/badges/custom.status.badge.dart';

/// A modern, fully customizable subscription pricing plan card for Subsyra.
///
/// Encapsulates:
/// - Plan category icon & selection checkmark indicator.
/// - Plan title, trial period badge, and pricing display with billing cadence.
/// - Optional savings badge/text with uniform alignment reservation.
/// - Plan description text and bulleted features checklist with dividers.
/// - Interactive state transitions (active selection border, background tint, and ink reaction).
/// - Comprehensive slot customizability (header, badges, icons, prices, features, actions).
class CustomPlansCard extends StatelessWidget {
  const CustomPlansCard({
    super.key,
    this.isSelected = false,
    this.onTap,
    this.title,
    this.titleWidget,
    this.titleStyle,
    this.price,
    this.priceWidget,
    this.priceStyle,
    this.billingPeriod,
    this.billingPeriodStyle,
    this.savingsText,
    this.savingsWidget,
    this.savingsStyle,
    this.reserveSavingsHeight = true,
    this.savingsHeight = 20.0,
    this.description,
    this.descriptionWidget,
    this.descriptionStyle,
    this.trialDays,
    this.trialBadge,
    this.trialBadgeLabel,
    this.trialBadgeIcon = LucideIcons.clock,
    this.reserveTrialHeight = true,
    this.trialHeight = 26.0,
    this.features,
    this.featureWidgets,
    this.featureBuilder,
    this.featureIcon,
    this.featureIconData = LucideIcons.check,
    this.featureIconSize = 14.0,
    this.featureIconColor,
    this.featureTextStyle,
    this.featureItemSpacing = 10.0,
    this.featuresDividerColor,
    this.featuresPadding = const EdgeInsets.only(top: 14.0),
    this.showFeaturesDivider = true,
    this.icon,
    this.iconData = LucideIcons.layers,
    this.iconSize = 18.0,
    this.iconColor,
    this.iconContainerSize = 40.0,
    this.iconContainerBorderRadius,
    this.iconContainerBackgroundColor,
    this.iconContainerBorder,
    this.showIcon = true,
    this.showSelectionIndicator = true,
    this.selectionIndicator,
    this.selectionIndicatorSize = 22.0,
    this.selectedIndicatorColor,
    this.unselectedIndicatorColor,
    this.selectedIndicatorIconData = LucideIcons.check,
    this.selectedIndicatorIconSize = 13.0,
    this.selectedIndicatorIconColor = Colors.white,
    this.unselectedIndicatorBorderColor,
    this.headerLeading,
    this.headerTrailing,
    this.headerSpacing = 16.0,
    this.priceSpacing = 16.0,
    this.descriptionSpacing = 8.0,
    this.featuresSpacing = 16.0,
    this.padding = const EdgeInsets.all(20.0),
    this.margin,
    this.width,
    this.height,
    this.borderRadius,
    this.backgroundColor,
    this.selectedBackgroundColor,
    this.unselectedBackgroundColor,
    this.borderColor,
    this.selectedBorderColor,
    this.unselectedBorderColor,
    this.selectedBorderWidth = 2.0,
    this.unselectedBorderWidth = 1.0,
    this.border,
    this.boxShadow,
    this.selectedShadow,
    this.unselectedShadow,
    this.badge,
    this.action,
    this.footer,
    this.customBody,
    this.animateTransitions = true,
    this.animationDuration = const Duration(milliseconds: 200),
    this.animationCurve = Curves.easeInOut,
    this.hoverColor,
    this.splashColor,
  });

  /// Whether this plan card is currently selected / active.
  final bool isSelected;

  /// Callback triggered when the card is tapped.
  final VoidCallback? onTap;

  /// Plan name or headline title string.
  final String? title;

  /// Custom widget override for [title].
  final Widget? titleWidget;

  /// Typography style for [title].
  final TextStyle? titleStyle;

  /// Formatted price text (e.g., "$29" or "₹2,490").
  final String? price;

  /// Custom widget override for [price].
  final Widget? priceWidget;

  /// Typography style for [price].
  final TextStyle? priceStyle;

  /// Billing period suffix (e.g., "/ month" or "/ year").
  final String? billingPeriod;

  /// Typography style for [billingPeriod].
  final TextStyle? billingPeriodStyle;

  /// Savings message string (e.g., "Save 17% vs monthly").
  final String? savingsText;

  /// Custom widget override for [savingsText].
  final Widget? savingsWidget;

  /// Typography style for [savingsText].
  final TextStyle? savingsStyle;

  /// If true, maintains a fixed height slot for the savings text to align cards uniformly.
  final bool reserveSavingsHeight;

  /// Height reserved for the savings slot when [reserveSavingsHeight] is true.
  final double savingsHeight;

  /// Short descriptive text about the plan.
  final String? description;

  /// Custom widget override for [description].
  final Widget? descriptionWidget;

  /// Typography style for [description].
  final TextStyle? descriptionStyle;

  /// Number of free trial days (renders a [CustomStatusBadge.info] if > 0).
  final int? trialDays;

  /// Complete widget override for the trial badge slot.
  final Widget? trialBadge;

  /// Explicit label override for the trial badge.
  final String? trialBadgeLabel;

  /// If true, maintains a fixed height slot for the trial badge to align cards uniformly. Defaults to true.
  final bool reserveTrialHeight;

  /// Height reserved for the trial badge slot when [reserveTrialHeight] is true. Defaults to 26.0.
  final double trialHeight;

  /// Icon displayed in the trial badge. Defaults to [LucideIcons.clock].
  final IconData trialBadgeIcon;

  /// List of feature strings displayed in the plan checklist.
  final List<String>? features;

  /// List of custom widgets displayed in the feature checklist.
  final List<Widget>? featureWidgets;

  /// Custom builder for individual feature entries.
  final Widget Function(BuildContext context, String feature, int index)? featureBuilder;

  /// Custom widget for feature bullet checklist icon.
  final Widget? featureIcon;

  /// Icon for feature bullet checklist items (supports [IconData] or [FaIconData]).
  final dynamic featureIconData;

  /// Size of the feature bullet icon. Defaults to 14.0.
  final double featureIconSize;

  /// Color of the feature bullet icon.
  final Color? featureIconColor;

  /// Typography style for feature bullet strings.
  final TextStyle? featureTextStyle;

  /// Spacing between consecutive feature checklist items. Defaults to 10.0.
  final double featureItemSpacing;

  /// Color of the subtle divider above the feature checklist.
  final Color? featuresDividerColor;

  /// Padding applied above the feature checklist section.
  final EdgeInsetsGeometry featuresPadding;

  /// Whether to display the top divider line above features. Defaults to true.
  final bool showFeaturesDivider;

  /// Leading category icon widget in the top card header.
  final Widget? icon;

  /// Convenient icon data for the category icon. Defaults to [LucideIcons.layers].
  final dynamic iconData;

  /// Size of the leading category icon. Defaults to 18.0.
  final double iconSize;

  /// Color of the leading category icon.
  final Color? iconColor;

  /// Dimension of the square icon container box. Defaults to 40.0.
  final double iconContainerSize;

  /// Corner radius of the icon container box. Defaults to [AppRadius.input].
  final BorderRadius? iconContainerBorderRadius;

  /// Fill background color of the icon container box.
  final Color? iconContainerBackgroundColor;

  /// Border outline for the icon container box.
  final BoxBorder? iconContainerBorder;

  /// Whether to display the leading category icon container. Defaults to true.
  final bool showIcon;

  /// Whether to display the radio checkmark selection indicator. Defaults to true.
  final bool showSelectionIndicator;

  /// Custom widget override for the selection checkmark indicator.
  final Widget? selectionIndicator;

  /// Diameter of the selection checkmark circle. Defaults to 22.0.
  final double selectionIndicatorSize;

  /// Background fill of the active selection circle. Defaults to `AppColors.primaryDark`.
  final Color? selectedIndicatorColor;

  /// Background fill of the inactive selection circle. Defaults to `theme.colorScheme.surface`.
  final Color? unselectedIndicatorColor;

  /// Icon shown inside the active selection circle. Defaults to [LucideIcons.check].
  final IconData selectedIndicatorIconData;

  /// Icon size inside the active selection circle. Defaults to 13.0.
  final double selectedIndicatorIconSize;

  /// Icon color inside the active selection circle. Defaults to [Colors.white].
  final Color selectedIndicatorIconColor;

  /// Border outline color of the inactive selection circle.
  final Color? unselectedIndicatorBorderColor;

  /// Custom leading widget replacing the top icon in the card header.
  final Widget? headerLeading;

  /// Custom trailing widget placed in the top header row (e.g. Popular badge).
  final Widget? headerTrailing;

  /// Spacing between the top header row and plan title. Defaults to 16.0.
  final double headerSpacing;

  /// Spacing between trial badge and price row. Defaults to 16.0.
  final double priceSpacing;

  /// Spacing between savings text and description. Defaults to 8.0.
  final double descriptionSpacing;

  /// Spacing between description and feature checklist. Defaults to 16.0.
  final double featuresSpacing;

  /// Internal card padding. Defaults to `EdgeInsets.all(20)`.
  final EdgeInsetsGeometry padding;

  /// External margin around the card.
  final EdgeInsetsGeometry? margin;

  /// Explicit card width.
  final double? width;

  /// Explicit card height.
  final double? height;

  /// Corner radius of the card. Defaults to [AppRadius.card] (16).
  final BorderRadiusGeometry? borderRadius;

  /// Background fill color fallback for both active and inactive states.
  final Color? backgroundColor;

  /// Background fill color when [isSelected] is true.
  final Color? selectedBackgroundColor;

  /// Background fill color when [isSelected] is false.
  final Color? unselectedBackgroundColor;

  /// Border color fallback.
  final Color? borderColor;

  /// Border outline color when [isSelected] is true. Defaults to `AppColors.primaryDark`.
  final Color? selectedBorderColor;

  /// Border outline color when [isSelected] is false. Defaults to `theme.colorScheme.outline`.
  final Color? unselectedBorderColor;

  /// Border stroke width when [isSelected] is true. Defaults to 2.0.
  final double selectedBorderWidth;

  /// Border stroke width when [isSelected] is false. Defaults to 1.0.
  final double unselectedBorderWidth;

  /// Complete border override replacing dynamic selection borders.
  final BoxBorder? border;

  /// Drop shadows fallback for both states.
  final List<BoxShadow>? boxShadow;

  /// Drop shadows when [isSelected] is true.
  final List<BoxShadow>? selectedShadow;

  /// Drop shadows when [isSelected] is false.
  final List<BoxShadow>? unselectedShadow;

  /// Optional pill badge displayed in the card header (e.g., "Most Popular").
  final Widget? badge;

  /// Optional bottom action CTA slot (e.g., "Get Started" button).
  final Widget? action;

  /// Optional footer widget displayed below the features checklist.
  final Widget? footer;

  /// Complete body override replacing standard content while keeping card frame & selection.
  final Widget? customBody;

  /// Whether active state changes animate smoothly. Defaults to true.
  final bool animateTransitions;

  /// Animation duration for selection state changes. Defaults to 200ms.
  final Duration animationDuration;

  /// Animation curve for selection state changes. Defaults to [Curves.easeInOut].
  final Curve animationCurve;

  /// Custom hover color on mouse enter.
  final Color? hoverColor;

  /// Custom splash color on press.
  final Color? splashColor;

  // ---------------------------------------------------------------------------
  // Helper: Icon Resolver
  // ---------------------------------------------------------------------------
  Widget? _resolveIcon({
    dynamic iconData,
    Widget? customWidget,
    required double size,
    required Color color,
  }) {
    if (customWidget != null) return customWidget;
    if (iconData == null) return null;

    if (iconData is FaIconData) {
      return FaIcon(iconData, size: size, color: color);
    } else if (iconData is IconData) {
      return Icon(iconData, size: size, color: color);
    } else if (iconData is Widget) {
      return iconData;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Build Top Header (Icon & Selection Radio / Badge)
  // ---------------------------------------------------------------------------
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Leading category icon box
    Widget? leading;
    if (headerLeading != null) {
      leading = headerLeading;
    } else if (showIcon) {
      final effectiveIconColor = iconColor ?? theme.colorScheme.onSurface;
      final resolvedIcon = _resolveIcon(
        customWidget: icon,
        iconData: iconData,
        size: iconSize,
        color: effectiveIconColor,
      );

      final effectiveRadius = iconContainerBorderRadius ??
          BorderRadius.circular(AppRadius.input);

      leading = Container(
        width: iconContainerSize,
        height: iconContainerSize,
        decoration: BoxDecoration(
          color: iconContainerBackgroundColor ?? theme.colorScheme.surface,
          border: iconContainerBorder ??
              Border.all(
                color: theme.colorScheme.outline,
              ),
          borderRadius: effectiveRadius,
        ),
        alignment: Alignment.center,
        child: resolvedIcon,
      );
    }

    // Trailing selection indicator / badge
    Widget? trailing;
    if (headerTrailing != null) {
      trailing = headerTrailing;
    } else if (showSelectionIndicator) {
      if (selectionIndicator != null) {
        trailing = selectionIndicator;
      } else {
        final activeIndicatorColor = selectedIndicatorColor ??
            (isDark ? theme.colorScheme.primary : AppColors.primaryDark);

        final inactiveIndicatorBorder = unselectedIndicatorBorderColor ??
            (isDark ? theme.colorScheme.outline : const Color(0xFFC9CCD3));

        trailing = Container(
          width: selectionIndicatorSize,
          height: selectionIndicatorSize,
          decoration: BoxDecoration(
            color: isSelected
                ? activeIndicatorColor
                : (unselectedIndicatorColor ?? theme.colorScheme.surface),
            shape: BoxShape.circle,
            border: isSelected
                ? null
                : Border.all(
                    color: inactiveIndicatorBorder,
                    width: 1.5,
                  ),
          ),
          alignment: Alignment.center,
          child: isSelected
              ? Icon(
                  selectedIndicatorIconData,
                  size: selectedIndicatorIconSize,
                  color: selectedIndicatorIconColor,
                )
              : null,
        );
      }
    }

    // Optional badge alongside selection indicator
    if (badge != null && trailing != null) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          badge!,
          const SizedBox(width: 8),
          trailing,
        ],
      );
    } else if (badge != null && trailing == null) {
      trailing = badge;
    }

    if (leading == null && trailing == null) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        leading ?? const SizedBox.shrink(),
        trailing ?? const SizedBox.shrink(),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build Title & Trial Badge
  // ---------------------------------------------------------------------------
  Widget _buildTitleAndTrial(BuildContext context) {
    final theme = Theme.of(context);

    Widget? titleContent;
    if (titleWidget != null) {
      titleContent = titleWidget;
    } else if (title != null && title!.isNotEmpty) {
      titleContent = Text(
        title!,
        style: titleStyle ??
            AppTypography.h3.copyWith(
              fontSize: AppScale.font(18),
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
      );
    }

    Widget? trialContent;
    if (trialBadge != null) {
      trialContent = trialBadge;
    } else if (trialDays != null && trialDays! > 0) {
      final label = trialBadgeLabel ?? '$trialDays Days Free Trial';
      trialContent = CustomStatusBadge.info(
        label: label,
        icon: trialBadgeIcon,
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 4,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (titleContent != null) titleContent,
        if (reserveTrialHeight) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: trialHeight,
            child: trialContent != null
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: trialContent,
                  )
                : null,
          ),
        ] else if (trialContent != null) ...[
          const SizedBox(height: 8),
          trialContent,
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build Price & Savings Row
  // ---------------------------------------------------------------------------
  Widget _buildPriceAndSavings(BuildContext context) {
    final theme = Theme.of(context);

    Widget? priceContent;
    if (priceWidget != null) {
      priceContent = priceWidget;
    } else if (price != null) {
      priceContent = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            price!,
            style: priceStyle ??
                AppTypography.h2.copyWith(
                  fontSize: AppScale.font(28),
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                  color: theme.colorScheme.onSurface,
                ),
          ),
          if (billingPeriod != null && billingPeriod!.isNotEmpty) ...[
            const SizedBox(width: 4),
            Text(
              billingPeriod!,
              style: billingPeriodStyle ??
                  AppTypography.r13.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
            ),
          ],
        ],
      );
    }

    // Savings line
    Widget? savingsContent;
    if (savingsWidget != null) {
      savingsContent = savingsWidget;
    } else if (savingsText != null && savingsText!.isNotEmpty) {
      savingsContent = Text(
        savingsText!,
        style: savingsStyle ??
            AppTypography.r12.copyWith(
              color: AppColors.successText,
            ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (priceContent != null) priceContent,
        if (reserveSavingsHeight)
          SizedBox(
            height: savingsHeight,
            child: savingsContent,
          )
        else if (savingsContent != null)
          savingsContent,
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build Feature Checklist Section
  // ---------------------------------------------------------------------------
  Widget _buildFeatures(BuildContext context) {
    final theme = Theme.of(context);

    final resolvedItems = <Widget>[];

    if (featureWidgets != null && featureWidgets!.isNotEmpty) {
      resolvedItems.addAll(featureWidgets!);
    } else if (features != null && features!.isNotEmpty) {
      for (int i = 0; i < features!.length; i++) {
        final feat = features![i];
        if (featureBuilder != null) {
          resolvedItems.add(featureBuilder!(context, feat, i));
        } else {
          final effectiveBulletColor =
              featureIconColor ?? theme.colorScheme.onSurface;

          final resolvedBullet = _resolveIcon(
            customWidget: featureIcon,
            iconData: featureIconData,
            size: featureIconSize,
            color: effectiveBulletColor,
          );

          resolvedItems.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: i < features!.length - 1 ? featureItemSpacing : 0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (resolvedBullet != null) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: resolvedBullet,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      feat,
                      style: featureTextStyle ??
                          AppTypography.r13.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      }
    }

    if (resolvedItems.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: featuresPadding,
      decoration: showFeaturesDivider
          ? BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: featuresDividerColor ?? AppColors.lightBorderSubtle,
                ),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: resolvedItems,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build Content
  // ---------------------------------------------------------------------------
  Widget _buildBody(BuildContext context) {
    if (customBody != null) return customBody!;

    Widget? descriptionContent;
    if (descriptionWidget != null) {
      descriptionContent = descriptionWidget;
    } else if (description != null && description!.isNotEmpty) {
      descriptionContent = Text(
        description!,
        style: descriptionStyle ??
            AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
              height: 1.5,
            ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context),
        SizedBox(height: headerSpacing),
        _buildTitleAndTrial(context),
        SizedBox(height: priceSpacing),
        _buildPriceAndSavings(context),
        if (descriptionContent != null) ...[
          SizedBox(height: descriptionSpacing),
          descriptionContent,
        ],
        SizedBox(height: featuresSpacing),
        _buildFeatures(context),
        if (action != null) ...[
          const SizedBox(height: 16),
          action!,
        ],
        if (footer != null) ...[
          const SizedBox(height: 12),
          footer!,
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Root Build
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBg = backgroundColor ??
        (isSelected
            ? (selectedBackgroundColor ?? theme.colorScheme.surface)
            : (unselectedBackgroundColor ?? theme.colorScheme.surface));

    final effectiveRadius = borderRadius ??
        BorderRadius.circular(AppRadius.card);

    final effectiveActiveBorderColor = selectedBorderColor ??
        (isDark ? theme.colorScheme.primary : AppColors.primaryDark);

    final effectiveInactiveBorderColor = unselectedBorderColor ??
        borderColor ??
        theme.colorScheme.outline;

    final effectiveBorder = border ??
        Border.all(
          color: isSelected
              ? effectiveActiveBorderColor
              : effectiveInactiveBorderColor,
          width: isSelected ? selectedBorderWidth : unselectedBorderWidth,
        );

    final effectiveShadow = isSelected
        ? (selectedShadow ?? boxShadow)
        : (unselectedShadow ?? boxShadow);

    final effectiveHover = hoverColor ??
        (isDark ? AppColors.hoverDark : AppColors.hoverLight);

    Widget cardContainer;
    if (animateTransitions) {
      cardContainer = AnimatedContainer(
        duration: animationDuration,
        curve: animationCurve,
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: effectiveBg,
          border: effectiveBorder,
          borderRadius: effectiveRadius,
          boxShadow: effectiveShadow,
        ),
        child: _buildBody(context),
      );
    } else {
      cardContainer = Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: effectiveBg,
          border: effectiveBorder,
          borderRadius: effectiveRadius,
          boxShadow: effectiveShadow,
        ),
        child: _buildBody(context),
      );
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius is BorderRadius
            ? effectiveRadius
            : BorderRadius.circular(AppRadius.card),
        hoverColor: effectiveHover,
        splashColor: splashColor,
        child: cardContainer,
      );
    }

    return cardContainer;
  }
}

/// Convenience alias for [CustomPlansCard].
typedef CustomPlanCard = CustomPlansCard;
