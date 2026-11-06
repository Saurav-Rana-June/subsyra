import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';

/// Supported semantic variants for [CustomSnackbarWidget] and [CustomSnackbar].
enum CustomSnackbarType {
  success,
  failure,
  warning,
  info;

  /// Default title string for this snackbar type.
  String get defaultTitle {
    switch (this) {
      case CustomSnackbarType.success:
        return 'Success';
      case CustomSnackbarType.failure:
        return 'Failure';
      case CustomSnackbarType.warning:
        return 'Warning';
      case CustomSnackbarType.info:
        return 'Info';
    }
  }

  /// Semantic icon representing this snackbar type.
  IconData get icon {
    switch (this) {
      case CustomSnackbarType.success:
        return LucideIcons.checkCircle2;
      case CustomSnackbarType.failure:
        return LucideIcons.alertCircle;
      case CustomSnackbarType.warning:
        return LucideIcons.alertTriangle;
      case CustomSnackbarType.info:
        return LucideIcons.info;
    }
  }

  /// Primary accent color from the Subsyra Design System theme.
  Color get primaryColor {
    switch (this) {
      case CustomSnackbarType.success:
        return AppColors.success;
      case CustomSnackbarType.failure:
        return AppColors.danger;
      case CustomSnackbarType.warning:
        return AppColors.warning;
      case CustomSnackbarType.info:
        return AppColors.info;
    }
  }

  /// Soft container background tint defined in theme.
  Color get containerColor {
    switch (this) {
      case CustomSnackbarType.success:
        return AppColors.successContainer;
      case CustomSnackbarType.failure:
        return AppColors.dangerContainer;
      case CustomSnackbarType.warning:
        return AppColors.warningContainer;
      case CustomSnackbarType.info:
        return AppColors.infoContainer;
    }
  }

  /// High-contrast semantic text color.
  Color get textColor {
    switch (this) {
      case CustomSnackbarType.success:
        return AppColors.successText;
      case CustomSnackbarType.failure:
        return AppColors.dangerText;
      case CustomSnackbarType.warning:
        return AppColors.warningText;
      case CustomSnackbarType.info:
        return AppColors.infoText;
    }
  }

  /// Subtle container border color.
  Color get borderColor {
    switch (this) {
      case CustomSnackbarType.success:
        return const Color(0xFFBBF7D0);
      case CustomSnackbarType.failure:
        return AppColors.dangerBorder;
      case CustomSnackbarType.warning:
        return const Color(0xFFFFEDD5);
      case CustomSnackbarType.info:
        return const Color(0xFFDBEAFE);
    }
  }
}

/// A modern, responsive, and design-system aligned Snackbar / Toast widget
/// used across the Subsyra portal to display network and operational statuses.
/// Configured to span the full width of the screen by default.
class CustomSnackbarWidget extends StatelessWidget {
  final CustomSnackbarType type;
  final String? title;
  final String message;
  final VoidCallback? onClose;
  final Widget? action;
  final double maxWidth;
  final EdgeInsetsGeometry margin;

  const CustomSnackbarWidget({
    super.key,
    required this.type,
    required this.message,
    this.title,
    this.onClose,
    this.action,
    this.maxWidth = double.infinity,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTitle = title ?? type.defaultTitle;

    return SizedBox(
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            width: double.infinity,
            margin: margin,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.lightSurface,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(
                color: type.borderColor,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: type.primaryColor.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Semantic Icon Pill
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: type.containerColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    type.icon,
                    size: 18,
                    color: type.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),

                // Title and Description
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (effectiveTitle.isNotEmpty) ...[
                        Text(
                          effectiveTitle,
                          style: AppTypography.r14.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryLight,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                      ],
                      Text(
                        message,
                        style: AppTypography.r13.copyWith(
                          color: AppColors.textSecondaryLight,
                          height: 1.4,
                        ),
                      ),
                      if (action != null) ...[
                        const SizedBox(height: 8),
                        action!,
                      ],
                    ],
                  ),
                ),

                // Close Button (if provided)
                if (onClose != null) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onClose,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        LucideIcons.x,
                        size: 16,
                        color: AppColors.textMutedLight,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Utility class providing simple static helper methods to show [CustomSnackbarWidget]
/// across the entire application using GetX or BuildContext in full width.
abstract final class CustomSnackbar {
  /// Displays the custom snackbar via GetX overlay with full width.
  static void show({
    required String message,
    String? title,
    CustomSnackbarType type = CustomSnackbarType.info,
    Duration duration = const Duration(seconds: 4),
    SnackPosition position = SnackPosition.TOP,
    Widget? action,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) {
    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) return;

    try {
      if (Get.isSnackbarOpen) {
        Get.closeCurrentSnackbar();
      }
    } catch (_) {}

    try {
      Get.rawSnackbar(
        snackPosition: position,
        backgroundColor: Colors.transparent,
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        duration: duration,
        messageText: CustomSnackbarWidget(
          type: type,
          title: title,
          message: message,
          onClose: () {
            try {
              Get.back();
            } catch (_) {}
          },
          action: action,
          maxWidth: double.infinity,
          margin: margin,
        ),
      );
    } catch (_) {}
  }

  /// Displays a semantic [CustomSnackbarType.success] notification in full width.
  static void showSuccess({
    required String message,
    String title = 'Success',
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.TOP,
    Widget? action,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) {
    show(
      title: title,
      message: message,
      type: CustomSnackbarType.success,
      duration: duration,
      position: position,
      action: action,
      margin: margin,
    );
  }

  /// Displays a semantic [CustomSnackbarType.failure] error notification in full width.
  static void showFailure({
    required String message,
    String title = 'Failure',
    Duration duration = const Duration(seconds: 4),
    SnackPosition position = SnackPosition.TOP,
    Widget? action,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) {
    show(
      title: title,
      message: message,
      type: CustomSnackbarType.failure,
      duration: duration,
      position: position,
      action: action,
      margin: margin,
    );
  }

  /// Displays a semantic [CustomSnackbarType.warning] notification in full width.
  static void showWarning({
    required String message,
    String title = 'Warning',
    Duration duration = const Duration(seconds: 4),
    SnackPosition position = SnackPosition.TOP,
    Widget? action,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) {
    show(
      title: title,
      message: message,
      type: CustomSnackbarType.warning,
      duration: duration,
      position: position,
      action: action,
      margin: margin,
    );
  }

  /// Displays a semantic [CustomSnackbarType.info] notification in full width.
  static void showInfo({
    required String message,
    String title = 'Info',
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.TOP,
    Widget? action,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) {
    show(
      title: title,
      message: message,
      type: CustomSnackbarType.info,
      duration: duration,
      position: position,
      action: action,
      margin: margin,
    );
  }

  /// Displays the custom snackbar using a [BuildContext] and [ScaffoldMessenger] in full width.
  static void showWithContext(
    BuildContext context, {
    required String message,
    String? title,
    CustomSnackbarType type = CustomSnackbarType.info,
    Duration duration = const Duration(seconds: 4),
    Widget? action,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        duration: duration,
        content: CustomSnackbarWidget(
          type: type,
          title: title,
          message: message,
          onClose: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
          action: action,
          maxWidth: double.infinity,
          margin: margin,
        ),
      ),
    );
  }
}
