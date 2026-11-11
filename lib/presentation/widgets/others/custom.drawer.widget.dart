import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Placement direction for [CustomDrawerWidget].
enum CustomDrawerPlacement {
  /// Slides in from the right edge (default).
  right,

  /// Slides in from the left edge.
  left,
}

/// A modern, fully customizable sliding drawer / slide-over panel for Subsyra.
///
/// Features:
/// - Smooth entrance slide & barrier fade animations.
/// - Responsive width clamping (never overflows small viewports or mobile screens).
/// - Placement control: [CustomDrawerPlacement.right] or [CustomDrawerPlacement.left].
/// - Flexible header slot: [title], [subtitle], [titleWidget], [subtitleWidget],
///   [headerLeading], [headerTrailing], or complete [header] override.
/// - Built-in dismissible barrier with configurable color and dismissal callback.
/// - Dedicated pinned [footer] slot with optional divider.
/// - Optional internal scrolling via [isScrollable].
/// - Static [CustomDrawerWidget.show] helper to present as an animated overlay route.
class CustomDrawerWidget extends StatefulWidget {
  const CustomDrawerWidget({
    super.key,
    required this.onClose,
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
    this.width = 480.0,
    this.placement = CustomDrawerPlacement.right,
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
    this.boxShadow,
    this.isScrollable = false,
    this.scrollPhysics,
    this.animationDuration = const Duration(milliseconds: 260),
    this.animationCurve = Curves.easeOutCubic,
    this.useRootOverlay = true,
  });

  /// Callback fired when the drawer requests to close (via close button, barrier tap, or escape).
  final VoidCallback onClose;

  /// Main body content of the drawer.
  final Widget? child;

  /// Alias for [child].
  final Widget? body;

  /// Text title for the header. Ignored if [titleWidget] or [header] is provided.
  final String? title;

  /// Typography style for [title].
  final TextStyle? titleStyle;

  /// Custom widget for the title area.
  final Widget? titleWidget;

  /// Optional subtitle text beneath the title.
  final String? subtitle;

  /// Typography style for [subtitle].
  final TextStyle? subtitleStyle;

  /// Custom widget for the subtitle area.
  final Widget? subtitleWidget;

  /// Optional widget placed before the title.
  final Widget? headerLeading;

  /// Optional widget placed after the title and before the close button.
  final Widget? headerTrailing;

  /// Complete override for the header row.
  final Widget? header;

  /// Pinned bottom footer widget (e.g. action buttons).
  final Widget? footer;

  /// Preferred drawer width (defaults to 480.0, clamped responsively).
  final double width;

  /// Screen edge from which the drawer slides in.
  final CustomDrawerPlacement placement;

  /// Drawer container background color (defaults to `theme.colorScheme.surface`).
  final Color? backgroundColor;

  /// Modal backdrop barrier color (defaults to 45% black).
  final Color? barrierColor;

  /// Whether tapping the backdrop barrier triggers [onClose].
  final bool barrierDismissible;

  /// Whether to display the default close icon button.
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

  /// Content padding for the body area.
  final EdgeInsetsGeometry padding;

  /// Padding around the header.
  final EdgeInsetsGeometry? headerPadding;

  /// Padding around the footer.
  final EdgeInsetsGeometry? footerPadding;

  /// Border radius for the drawer container.
  final BorderRadius? borderRadius;

  /// Custom drop shadows for the drawer panel.
  final List<BoxShadow>? boxShadow;

  /// Whether to wrap the body in a [SingleChildScrollView].
  final bool isScrollable;

  /// Scroll physics if [isScrollable] is true.
  final ScrollPhysics? scrollPhysics;

  /// Duration of entrance and exit animations.
  final Duration animationDuration;

  /// Curve of entrance and exit animations.
  final Curve animationCurve;

  /// Whether to hoist this drawer into the root [Overlay] via [OverlayPortal]
  /// so it renders above the entire app chrome (topbar, sidebar, and screen stack).
  ///
  /// Defaults to `true`. Automatically bypassed inside [PopupRoute] modal routes
  /// such as [CustomDrawerWidget.show].
  final bool useRootOverlay;

  /// Presents the [CustomDrawerWidget] as an animated modal route.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget Function(BuildContext context, VoidCallback close) builder,
    double width = 480.0,
    CustomDrawerPlacement placement = CustomDrawerPlacement.right,
    bool barrierDismissible = true,
    Color? barrierColor,
    Duration duration = const Duration(milliseconds: 260),
  }) {
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: 'DrawerBarrier',
      barrierColor:
          barrierColor ?? AppColors.primaryDark.withValues(alpha: 0.45),
      transitionDuration: duration,
      pageBuilder: (ctx, anim, secondaryAnim) {
        return builder(ctx, () => Navigator.of(ctx).pop());
      },
      transitionBuilder: (ctx, anim, secondaryAnim, child) {
        final curve = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        final beginOffset = placement == CustomDrawerPlacement.right
            ? const Offset(1.0, 0.0)
            : const Offset(-1.0, 0.0);
        return SlideTransition(
          position: Tween<Offset>(
            begin: beginOffset,
            end: Offset.zero,
          ).animate(curve),
          child: child,
        );
      },
    );
  }

  @override
  State<CustomDrawerWidget> createState() => _CustomDrawerWidgetState();
}

class _CustomDrawerWidgetState extends State<CustomDrawerWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  late final OverlayPortalController _portalController;

  @override
  void initState() {
    super.initState();
    _portalController = OverlayPortalController()..show();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: widget.animationCurve,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

    final beginOffset = widget.placement == CustomDrawerPlacement.right
        ? const Offset(1.0, 0.0)
        : const Offset(-1.0, 0.0);

    _slideAnimation = Tween<Offset>(
      begin: beginOffset,
      end: Offset.zero,
    ).animate(curved);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleClose() {
    _controller.reverse().then((_) {
      if (mounted) {
        widget.onClose();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shouldUseRootPortal =
        widget.useRootOverlay &&
        ModalRoute.of(context) is! PopupRoute<dynamic> &&
        Overlay.maybeOf(context, rootOverlay: true) != null;

    if (shouldUseRootPortal) {
      return OverlayPortal.targetsRootOverlay(
        controller: _portalController,
        overlayChildBuilder: _buildDrawerSurface,
        child: const SizedBox.shrink(),
      );
    }

    return _buildDrawerSurface(context);
  }

  Widget _buildDrawerSurface(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final effectiveWidth = math.min(widget.width, screenWidth * 0.95);

    final defaultBg = theme.colorScheme.surface;
    final defaultBarrier = AppColors.primaryDark.withValues(alpha: 0.45);

    final defaultRadius = widget.placement == CustomDrawerPlacement.right
        ? const BorderRadius.horizontal(left: Radius.circular(16))
        : const BorderRadius.horizontal(right: Radius.circular(16));

    final defaultShadow = [
      BoxShadow(
        color: AppColors.primaryDark.withValues(alpha: 0.12),
        blurRadius: 30,
        offset: widget.placement == CustomDrawerPlacement.right
            ? const Offset(-6, 0)
            : const Offset(6, 0),
      ),
    ];

    return SizedBox.expand(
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

              // Drawer Panel
              Align(
                alignment: widget.placement == CustomDrawerPlacement.right
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Container(
                    width: effectiveWidth,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: widget.backgroundColor ?? defaultBg,
                      borderRadius: widget.borderRadius ?? defaultRadius,
                      boxShadow: widget.boxShadow ?? defaultShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Header
                          _buildHeader(context),

                          if (widget.showHeaderDivider)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color:
                                  widget.headerDividerColor ??
                                  AppColors.lightBorder,
                            ),

                          // Body Content
                          Expanded(child: _buildBody(context)),

                          // Footer
                          if (widget.showFooterDivider && widget.footer != null)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color:
                                  widget.footerDividerColor ??
                                  AppColors.lightBorder,
                            ),

                          if (widget.footer != null) _buildFooter(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (widget.header != null) {
      return Padding(
        padding:
            widget.headerPadding ?? const EdgeInsets.fromLTRB(24, 24, 24, 0),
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

    return Padding(
      padding:
          widget.headerPadding ?? const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.headerLeading != null) ...[
            widget.headerLeading!,
            const SizedBox(width: 12),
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
                        AppTypography.r12.copyWith(
                          color: AppColors.textSecondaryLight,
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
    return IconButton(
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: const EdgeInsets.all(6),
      splashRadius: 18,
      icon: const Icon(
        LucideIcons.x,
        size: 18,
        color: AppColors.textPrimaryLight,
      ),
      tooltip: 'Close',
      onPressed: _handleClose,
    );
  }

  Widget _buildBody(BuildContext context) {
    final bodyContent = widget.child ?? widget.body ?? const SizedBox.shrink();

    if (widget.isScrollable) {
      return SingleChildScrollView(
        physics: widget.scrollPhysics ?? const BouncingScrollPhysics(),
        padding: widget.padding,
        child: bodyContent,
      );
    }

    return Padding(padding: widget.padding, child: bodyContent);
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: widget.footerPadding ?? const EdgeInsets.all(24),
      child: widget.footer!,
    );
  }
}
