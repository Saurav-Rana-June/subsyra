import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// A modern, fully customizable modal dialog component for Subsyra.
///
/// Features:
/// - Smooth entrance scale & barrier fade animations.
/// - Responsive width clamping (never overflows small screens or mobile viewports).
/// - Flexible header slot: [title], [subtitle], [titleWidget], [subtitleWidget],
///   [headerLeading] icon/badge, [headerTrailing], or complete [header] override.
/// - Built-in dismissible barrier with configurable color and dismissal callback.
/// - Built-in or custom close icon button with [onClose] callback.
/// - Dedicated [footer] slot for action buttons (Cancel, Confirm, Save).
/// - Automatic vertical scroll containment via [isScrollable] (defaults to `true`).
/// - Static [CustomModalWidget.show] helper to present as an animated modal route.
class CustomModalWidget extends StatefulWidget {
  const CustomModalWidget({
    super.key,
    this.onClose,
    this.child,
    this.body,
    this.title,
    this.titleStyle,
    this.titleWidget,
    this.subtitle,
    this.subtitleStyle,
    this.subtitleWidget,
    this.headerLeading,
    this.headerTrailing,
    this.header,
    this.footer,
    this.maxWidth = 480.0,
    this.maxHeight,
    this.backgroundColor,
    this.barrierColor,
    this.barrierDismissible = true,
    this.showCloseButton = true,
    this.closeButton,
    this.showHeaderDivider = false,
    this.showFooterDivider = false,
    this.headerDividerColor,
    this.footerDividerColor,
    this.padding = const EdgeInsets.all(24),
    this.headerPadding,
    this.footerPadding,
    this.borderRadius,
    this.border,
    this.boxShadow,
    this.clipBehavior = Clip.antiAlias,
    this.isScrollable = true,
    this.scrollPhysics,
    this.isOverlay = true,
    this.animationDuration = const Duration(milliseconds: 240),
    this.animationCurve = Curves.easeOutCubic,
  });

  /// Callback fired when the modal requests to close (via close button or barrier tap).
  final VoidCallback? onClose;

  /// Main body content of the modal.
  final Widget? child;

  /// Alias for [child].
  final Widget? body;

  /// Title text for the header. Ignored if [titleWidget] or [header] is provided.
  final String? title;

  /// Typography style for [title].
  final TextStyle? titleStyle;

  /// Custom widget for the title area.
  final Widget? titleWidget;

  /// Subtitle or helper text beneath the title.
  final String? subtitle;

  /// Typography style for [subtitle].
  final TextStyle? subtitleStyle;

  /// Custom widget for the subtitle area.
  final Widget? subtitleWidget;

  /// Optional leading widget in the header (e.g. alert icon, badge).
  final Widget? headerLeading;

  /// Optional trailing widget placed before the close button.
  final Widget? headerTrailing;

  /// Complete override for the header row.
  final Widget? header;

  /// Bottom footer widget (e.g. action buttons row).
  final Widget? footer;

  /// Maximum card width (default: 480.0, clamped responsively).
  final double maxWidth;

  /// Optional maximum card height constraint.
  final double? maxHeight;

  /// Dialog card background color (defaults to `theme.colorScheme.surface`).
  final Color? backgroundColor;

  /// Modal backdrop barrier color (defaults to 45% black).
  final Color? barrierColor;

  /// Whether tapping the backdrop barrier triggers [onClose].
  final bool barrierDismissible;

  /// Whether to display the close icon button in the header.
  final bool showCloseButton;

  /// Custom close button widget override.
  final Widget? closeButton;

  /// Whether to render a horizontal divider under the header.
  final bool showHeaderDivider;

  /// Whether to render a horizontal divider above the footer.
  final bool showFooterDivider;

  /// Divider color for the header line.
  final Color? headerDividerColor;

  /// Divider color for the footer line.
  final Color? footerDividerColor;

  /// Padding inside the modal card.
  final EdgeInsetsGeometry padding;

  /// Header padding override.
  final EdgeInsetsGeometry? headerPadding;

  /// Footer padding override.
  final EdgeInsetsGeometry? footerPadding;

  /// Border radius of the modal card (default: 16.0).
  final BorderRadius? borderRadius;

  /// Outline border for the modal card.
  final BoxBorder? border;

  /// Custom drop shadows for the modal card.
  final List<BoxShadow>? boxShadow;

  /// Card clipping behavior (default: [Clip.antiAlias]).
  final Clip clipBehavior;

  /// Whether the body content is wrapped in a [SingleChildScrollView] to prevent overflow.
  final bool isScrollable;

  /// Scroll physics if [isScrollable] is true.
  final ScrollPhysics? scrollPhysics;

  /// Whether this modal is positioned as a full overlay in a [Stack].
  /// When `true` (default), the widget is wrapped in [Positioned.fill] with its own backdrop barrier.
  /// Set to `false` when presenting as a standalone dialog route (e.g. via [showDialog] or [CustomModalWidget.show]).
  final bool isOverlay;

  /// Duration of entrance animation.
  final Duration animationDuration;

  /// Curve of entrance animation.
  final Curve animationCurve;

  /// Presents the [CustomModalWidget] as an animated modal dialog route.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget Function(BuildContext context, VoidCallback close) builder,
    bool barrierDismissible = true,
    Color? barrierColor,
    Duration duration = const Duration(milliseconds: 240),
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'ModalBarrier',
      barrierColor:
          barrierColor ?? AppColors.primaryDark.withValues(alpha: 0.45),
      transitionDuration: duration,
      pageBuilder: (ctx, anim, secondaryAnim) {
        return builder(ctx, () => Navigator.of(ctx).pop());
      },
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curve = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curve,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curve),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<CustomModalWidget> createState() => _CustomModalWidgetState();
}

class _CustomModalWidgetState extends State<CustomModalWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    final curved = CurvedAnimation(
      parent: _animController,
      curve: widget.animationCurve,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(curved);

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleClose() {
    _animController.reverse().then((_) {
      if (mounted) {
        widget.onClose?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final screenHeight = mediaQuery.size.height;

    final effectiveMaxWidth = math.min(widget.maxWidth, screenWidth * 0.92);
    final effectiveMaxHeight = widget.maxHeight ?? (screenHeight * 0.88);

    final defaultBg = theme.colorScheme.surface;
    final defaultBarrier = AppColors.primaryDark.withValues(alpha: 0.45);
    final defaultRadius = BorderRadius.circular(AppRadius.card);

    final defaultShadow = [
      BoxShadow(
        color: AppColors.primaryDark.withValues(alpha: 0.16),
        blurRadius: 36,
        offset: const Offset(0, 12),
      ),
    ];

    final dialogCard = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: effectiveMaxWidth,
              maxHeight: effectiveMaxHeight,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: widget.backgroundColor ?? defaultBg,
                borderRadius: widget.borderRadius ?? defaultRadius,
                border: widget.border,
                boxShadow: widget.boxShadow ?? defaultShadow,
              ),
              clipBehavior: widget.clipBehavior,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    _buildHeader(context),

                    if (widget.showHeaderDivider)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color:
                            widget.headerDividerColor ?? AppColors.lightBorder,
                      ),

                    // Body Content (scrollable or fixed)
                    Flexible(child: _buildBody(context)),

                    // Footer
                    if (widget.showFooterDivider && widget.footer != null)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color:
                            widget.footerDividerColor ?? AppColors.lightBorder,
                      ),

                    if (widget.footer != null) _buildFooter(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.isOverlay) {
      return Positioned.fill(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: widget.barrierColor ?? defaultBarrier,
            child: Stack(
              children: [
                // Backdrop dismiss detector
                if (widget.barrierDismissible)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _handleClose,
                    ),
                  ),

                // Centered Dialog Card
                dialogCard,
              ],
            ),
          ),
        ),
      );
    }

    return FadeTransition(opacity: _fadeAnimation, child: dialogCard);
  }

  Widget _buildHeader(BuildContext context) {
    if (widget.header != null) {
      return Padding(
        padding: widget.headerPadding ?? widget.padding,
        child: widget.header!,
      );
    }

    final hasTitle = widget.title != null || widget.titleWidget != null;
    final hasSubtitle =
        widget.subtitle != null || widget.subtitleWidget != null;
    final hasContent =
        hasTitle ||
        hasSubtitle ||
        widget.headerLeading != null ||
        widget.headerTrailing != null;

    if (!hasContent && !widget.showCloseButton) {
      return const SizedBox.shrink();
    }

    final headerInsets =
        widget.headerPadding ??
        EdgeInsets.fromLTRB(
          _getLeftPadding(widget.padding),
          _getTopPadding(widget.padding),
          _getRightPadding(widget.padding),
          16,
        );

    return Padding(
      padding: headerInsets,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.headerLeading != null) ...[
            widget.headerLeading!,
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.titleWidget != null)
                  widget.titleWidget!
                else if (widget.title != null)
                  Text(
                    widget.title!,
                    style:
                        widget.titleStyle ??
                        AppTypography.h3.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryLight,
                        ),
                  ),
                if (widget.subtitleWidget != null) ...[
                  const SizedBox(height: 4),
                  widget.subtitleWidget!,
                ] else if (widget.subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle!,
                    style:
                        widget.subtitleStyle ??
                        AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                          height: 1.45,
                        ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.headerTrailing != null) ...[
            const SizedBox(width: 8),
            widget.headerTrailing!,
          ],
          if (widget.showCloseButton) ...[
            const SizedBox(width: 8),
            widget.closeButton ?? _buildDefaultCloseButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildDefaultCloseButton() {
    return InkWell(
      onTap: _handleClose,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.lightInputBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: const Icon(
          LucideIcons.x,
          size: 16,
          color: AppColors.textPrimaryLight,
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final bodyContent = widget.child ?? widget.body ?? const SizedBox.shrink();

    final bodyInsets = EdgeInsets.fromLTRB(
      _getLeftPadding(widget.padding),
      (widget.header != null ||
              widget.title != null ||
              widget.titleWidget != null)
          ? 0
          : _getTopPadding(widget.padding),
      _getRightPadding(widget.padding),
      widget.footer != null ? 16 : _getBottomPadding(widget.padding),
    );

    if (widget.isScrollable) {
      return SingleChildScrollView(
        physics: widget.scrollPhysics ?? const BouncingScrollPhysics(),
        padding: bodyInsets,
        child: bodyContent,
      );
    }

    return Padding(padding: bodyInsets, child: bodyContent);
  }

  Widget _buildFooter(BuildContext context) {
    final footerInsets =
        widget.footerPadding ??
        EdgeInsets.fromLTRB(
          _getLeftPadding(widget.padding),
          0,
          _getRightPadding(widget.padding),
          _getBottomPadding(widget.padding),
        );

    return Padding(padding: footerInsets, child: widget.footer!);
  }

  double _getLeftPadding(EdgeInsetsGeometry insets) {
    if (insets is EdgeInsets) return insets.left;
    return 24.0;
  }

  double _getRightPadding(EdgeInsetsGeometry insets) {
    if (insets is EdgeInsets) return insets.right;
    return 24.0;
  }

  double _getTopPadding(EdgeInsetsGeometry insets) {
    if (insets is EdgeInsets) return insets.top;
    return 24.0;
  }

  double _getBottomPadding(EdgeInsetsGeometry insets) {
    if (insets is EdgeInsets) return insets.bottom;
    return 24.0;
  }
}
