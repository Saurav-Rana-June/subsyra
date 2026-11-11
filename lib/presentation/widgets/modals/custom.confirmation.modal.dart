import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.outlined.button.dart';
import 'package:subsyra/presentation/widgets/buttons/custom.primary.button.dart';
import 'package:subsyra/presentation/widgets/cards/custom.primary.card.dart';

/// A modern, theme-driven confirmation modal for user confirmations across Subsyra.
///
/// Features:
/// - Reusable for destructive actions, warnings, plan changes, and critical transactions.
/// - Integrated with Subsyra's design system ([CustomPrimaryCard], [CustomPrimaryButton], [CustomOutlinedButton]).
/// - Customizable title, message, leading icon with semantic container styling.
/// - Optional custom content body slot (e.g. proration summary, warning checkboxes).
/// - Static [CustomConfirmationModal.show] helper returning a `Future<bool?>`.
/// - Supports both light and dark mode out-of-the-box.
class CustomConfirmationModal extends StatelessWidget {
  const CustomConfirmationModal({
    super.key,
    required this.title,
    this.message,
    this.subtitle,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.isDestructive = false,
    this.isLoading = false,
    this.iconData,
    this.icon,
    this.iconColor,
    this.iconBackgroundColor,
    this.confirmButtonColor,
    this.confirmButtonTextColor,
    this.customContent,
    this.maxWidth = 440.0,
    this.padding,
    this.showCloseButton = true,
    this.showCancelButton = true,
    this.titleStyle,
    this.messageStyle,
    this.onConfirm,
    this.onCancel,
  });

  /// Displays the confirmation modal using standard Flutter / GetX dialogs.
  ///
  /// Returns `true` if confirmed, `false` or `null` if cancelled/dismissed.
  static Future<bool?> show({
    BuildContext? context,
    required String title,
    String? message,
    String? subtitle,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDestructive = false,
    bool isLoading = false,
    dynamic iconData,
    Widget? icon,
    Color? iconColor,
    Color? iconBackgroundColor,
    Color? confirmButtonColor,
    Color? confirmButtonTextColor,
    Widget? customContent,
    double maxWidth = 440.0,
    EdgeInsetsGeometry? padding,
    bool showCloseButton = true,
    bool showCancelButton = true,
    bool barrierDismissible = true,
    TextStyle? titleStyle,
    TextStyle? messageStyle,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) async {
    final effectiveContext = context ?? Get.context;
    if (effectiveContext == null) return false;

    return showDialog<bool>(
      context: effectiveContext,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext dialogContext) {
        return CustomConfirmationModal(
          title: title,
          message: message,
          subtitle: subtitle,
          confirmText: confirmText,
          cancelText: cancelText,
          isDestructive: isDestructive,
          isLoading: isLoading,
          iconData: iconData,
          icon: icon,
          iconColor: iconColor,
          iconBackgroundColor: iconBackgroundColor,
          confirmButtonColor: confirmButtonColor,
          confirmButtonTextColor: confirmButtonTextColor,
          customContent: customContent,
          maxWidth: maxWidth,
          padding: padding,
          showCloseButton: showCloseButton,
          showCancelButton: showCancelButton,
          titleStyle: titleStyle,
          messageStyle: messageStyle,
          onConfirm: () {
            Navigator.of(dialogContext).pop(true);
            onConfirm?.call();
          },
          onCancel: () {
            Navigator.of(dialogContext).pop(false);
            onCancel?.call();
          },
        );
      },
    );
  }

  /// Displays a standard confirmation modal before signing the user out.
  static Future<bool?> confirmSignOut(BuildContext context) {
    return show(
      context: context,
      title: 'Sign out?',
      message:
          'You will be signed out of this device and redirected to the login screen.',
      confirmText: 'Sign out',
      cancelText: 'Cancel',
      isDestructive: true,
      iconData: LucideIcons.logOut,
    );
  }

  /// Displays a standard confirmation modal before logging out all other sessions.
  static Future<bool?> confirmLogoutOtherDevices(BuildContext context) {
    return show(
      context: context,
      title: 'Log out all other devices?',
      message:
          'This will terminate all active sessions on other browsers and devices. Your current session will remain signed in.',
      confirmText: 'Log out all devices',
      cancelText: 'Cancel',
      isDestructive: true,
      iconData: LucideIcons.logOut,
    );
  }

  /// Title heading for the confirmation dialog.
  final String title;

  /// Main explanatory message.
  final String? message;

  /// Optional subtitle rendered below the title.
  final String? subtitle;

  /// Label for the primary confirmation button (default: 'Confirm').
  final String confirmText;

  /// Label for the dismissal button (default: 'Cancel').
  final String cancelText;

  /// Whether this is a destructive action (styles confirm button in danger red).
  final bool isDestructive;

  /// Whether the confirmation button displays a loading spinner.
  final bool isLoading;

  /// IconData or FaIconData for the dialog header leading icon.
  final dynamic iconData;

  /// Custom icon widget override (takes precedence over [iconData]).
  final Widget? icon;

  /// Custom color for the leading icon.
  final Color? iconColor;

  /// Custom background surface color for the leading icon container.
  final Color? iconBackgroundColor;

  /// Custom background color for the confirm button.
  final Color? confirmButtonColor;

  /// Custom text color for the confirm button.
  final Color? confirmButtonTextColor;

  /// Optional custom widget rendered between the message and action buttons.
  final Widget? customContent;

  /// Maximum horizontal width constraint for the modal (default: 440.0).
  final double maxWidth;

  /// Padding around the modal content (defaults to 24.0 all sides).
  final EdgeInsetsGeometry? padding;

  /// Whether to render a close button (X) in the upper right.
  final bool showCloseButton;

  /// Whether to render the cancel button alongside the confirm button.
  final bool showCancelButton;

  /// Custom text style for [title].
  final TextStyle? titleStyle;

  /// Custom text style for [message].
  final TextStyle? messageStyle;

  /// Callback executed when the confirm button is clicked.
  final VoidCallback? onConfirm;

  /// Callback executed when the cancel/close button is clicked.
  final VoidCallback? onCancel;

  Widget? _resolveIcon(BuildContext context) {
    if (icon != null) return icon;
    if (iconData == null && !isDestructive) return null;

    final theme = Theme.of(context);
    final effectiveIconData =
        iconData ??
        (isDestructive ? LucideIcons.alertTriangle : LucideIcons.info);

    final effectiveColor =
        iconColor ??
        (isDestructive ? AppColors.dangerText : theme.colorScheme.primary);

    if (effectiveIconData is IconData) {
      return Icon(effectiveIconData, size: 22, color: effectiveColor);
    } else if (effectiveIconData is Widget) {
      return effectiveIconData;
    }
    return null;
  }

  Color _resolveIconBg(BuildContext context) {
    if (iconBackgroundColor != null) return iconBackgroundColor!;
    final theme = Theme.of(context);

    if (isDestructive) {
      return theme.brightness == Brightness.dark
          ? AppColors.dangerContainer
          : AppColors.dangerContainer;
    }

    return theme.colorScheme.surfaceContainerHighest;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveIcon = _resolveIcon(context);
    final effectiveIconBg = _resolveIconBg(context);
    final bool hasSubtitle = subtitle != null && subtitle!.isNotEmpty;

    final effectiveTitleStyle =
        titleStyle ??
        AppTypography.h3.copyWith(
          fontSize: AppScale.font(18),
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: CustomPrimaryCard(
          padding: padding ?? const EdgeInsets.all(24),
          borderRadius: BorderRadius.circular(AppRadius.card),
          backgroundColor: theme.colorScheme.surface,
          borderColor: theme.colorScheme.outline,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Leading Icon + Title + Close Button
              Row(
                crossAxisAlignment: hasSubtitle
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  if (effectiveIcon != null) ...[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: effectiveIconBg,
                        borderRadius: BorderRadius.circular(AppRadius.input),
                      ),
                      alignment: Alignment.center,
                      child: effectiveIcon,
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: hasSubtitle
                        ? Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(title, style: effectiveTitleStyle),
                                const SizedBox(height: 4),
                                Text(
                                  subtitle!,
                                  style: AppTypography.r12.copyWith(
                                    color: AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Text(title, style: effectiveTitleStyle),
                  ),
                  if (showCloseButton)
                    IconButton(
                      onPressed:
                          onCancel ?? () => Navigator.of(context).pop(false),
                      icon: const Icon(LucideIcons.x, size: 18),
                      color: AppColors.textSecondaryLight,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      splashRadius: 18,
                    ),
                ],
              ),

              // Description Message
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  message!,
                  style:
                      messageStyle ??
                      AppTypography.r14.copyWith(
                        color: AppColors.textSecondaryLight,
                        height: 1.5,
                      ),
                ),
              ],

              // Custom content slot
              if (customContent != null) ...[
                const SizedBox(height: 16),
                customContent!,
              ],

              const SizedBox(height: 24),

              // Action Buttons (Wrap prevents horizontal overflow on narrow viewports or long labels)
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    if (showCancelButton)
                      CustomOutlinedButton(
                        text: cancelText,
                        onPressed:
                            onCancel ?? () => Navigator.of(context).pop(false),
                        height: 42,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        fontSize: 13,
                      ),
                    CustomPrimaryButton(
                      text: confirmText,
                      onPressed:
                          onConfirm ?? () => Navigator.of(context).pop(true),
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      fontSize: 13,
                      backgroundColor: isDestructive
                          ? AppColors.danger
                          : (confirmButtonColor ?? theme.colorScheme.primary),
                      foregroundColor:
                          confirmButtonTextColor ?? AppColors.lightSurface,
                      isLoading: isLoading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
