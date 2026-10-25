import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/dashboard/controllers/dashboard.controller.dart';

/// Root Dashboard Screen setup.
///
/// Implements `GetView<DashboardController>` and responsive listener registrations
/// according to the design system blueprint.
class DashboardScreen extends GetView<DashboardController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Registers media query listener for browser resize triggers (Layer 1 of responsive architecture)
    MediaQuery.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: AppScale.contentMaxWidth()),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppScale.pagePaddingHorizontal(),
                vertical: AppScale.sectionPaddingVertical(),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    AppIcons.dashboard,
                    size: AppScale.icon(48),
                    color: AppColors.accentOrange,
                  ),
                  Spacing.s16.h,
                  Text(
                    'Subsyra Web Portal',
                    style: AppTypography.h1.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Spacing.s8.h,
                  Text(
                    'Responsive Design System & Clean Architecture Ready',
                    style: AppTypography.r16.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Spacing.s24.h,
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Breakpoint: ${AppScale.isDesktop ? "Desktop (>1024px)" : AppScale.isTablet ? "Tablet (600-1024px)" : "Mobile (<600px)"}',
                      style: AppTypography.r12.copyWith(
                        color: AppColors.successText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
