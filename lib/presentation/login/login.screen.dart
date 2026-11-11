import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Pixel-perfect Login Screen matching the Subsyra Web reference design.
///
/// Follows Clean Architecture and the screen clean code rule:
/// contains purely declarative UI broken into focused, reusable helper methods.
/// Fully theme-driven: all colors, typographies, radiuses, and sizes are resolved
/// from [Theme.of], [AppColors], [AppTypography], and [AppRadius] so that top-level
/// alterations in theme.dart seamlessly cascade throughout this screen.
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  /// Backwards-compatible aliases for brand logo asset paths
  static const String svgLogoAsset = LoginController.svgLogoAsset;
  static const String pngLogoAsset = LoginController.pngLogoAsset;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bool isDesktop = mediaQuery.size.width > 1024;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          SafeArea(
            child: isDesktop
                ? _buildDesktopLayout(context)
                : _buildMobileTabletLayout(context),
          ),
          _buildTwoFactorChallengeModal(),
        ],
      ),
    );
  }

  Widget _buildTwoFactorChallengeModal() {
    return Obx(() {
      if (!controller.isAwaitingTwoFactor.value) {
        return const SizedBox.shrink();
      }
      return CustomModalWidget(
        title: 'Two-factor verification',
        subtitle:
            'Enter the 6-digit code from your authenticator app or a recovery code.',
        maxWidth: 420,
        onClose: controller.cancelTwoFactorChallenge,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              label: 'Verification or recovery code',
              hintText: '123456 or SUB-1234-5678',
              controller: controller.twoFactorCodeController,
            ),
            if (controller.twoFactorError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  controller.twoFactorError.value,
                  style: AppTypography.r12.copyWith(color: AppColors.dangerText),
                ),
              ),
          ],
        ),
        footer: Row(
          children: [
            Expanded(
              child: CustomOutlinedButton(
                text: 'Cancel',
                height: 44,
                onPressed: controller.cancelTwoFactorChallenge,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomPrimaryButton(
                text: 'Verify & sign in',
                isLoading: controller.isVerifyingTwoFactor.value,
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.lightSurface,
                height: 44,
                onPressed: controller.submitTwoFactorCode,
              ),
            ),
          ],
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Top-Level Layout Builders
  // ---------------------------------------------------------------------------
  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left Column: Logo + Centered Form + Copyright Footer
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBrandLogo(height: 60),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _buildLoginForm(context),
                      ),
                    ),
                  ),
                ),
                _buildCopyrightFooter(context),
              ],
            ),
          ),
        ),

        // Right Column: Showcase Card
        Expanded(flex: 6, child: _buildShowcaseCard(context, isDesktop: true)),
      ],
    );
  }

  Widget _buildMobileTabletLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBrandLogo(height: 48),
              Spacing.s32.h,
              _buildLoginForm(context),
              Spacing.s40.h,
              _buildShowcaseCard(context, isDesktop: false),
              Spacing.s32.h,
              Center(child: _buildCopyrightFooter(context)),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Left Form & Input Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildLoginForm(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFormHeader(context),
          Spacing.s28.h,
          _buildEmailField(),
          Spacing.s20.h,
          _buildPasswordField(context),
          Spacing.s16.h,
          _buildRememberAndForgotRow(context),
          Spacing.s24.h,
          _buildSubmitButton(context),
          Spacing.s24.h,
          _buildRequestAccessRow(context),
        ],
      ),
    );
  }

  Widget _buildFormHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: AppTypography.h2.copyWith(
            fontSize: AppScale.font(28),
            color: theme.colorScheme.onSurface,
          ),
        ),
        Spacing.s8.h,
        Text(
          'Log in with your email and password to continue to your dashboard.',
          style: AppTypography.r14.copyWith(
            color: AppColors.textSecondaryLight,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Obx(
      () => CustomTextField(
        label: 'Email',
        controller: controller.emailController,
        validator: controller.validateEmail,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        hintText: 'name@company.com',
        prefixIconData: AppIcons.email,
        showSuggestions: controller.showEmailSuggestions.value,
        suggestions: controller.emailSuggestions,
        onSuggestionSelected: controller.selectEmailSuggestion,
        onTap: controller.onEmailFieldTapped,
      ),
    );
  }

  Widget _buildPasswordField(BuildContext context) {
    return Obx(
      () => CustomTextField(
        label: 'Password',
        controller: controller.passwordController,
        validator: controller.validatePassword,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) => controller.onLoginPressed(),
        obscureText: !controller.isPasswordVisible.value,
        hintText: 'Enter your password',
        prefixIconData: AppIcons.lock,
        suffixIcon: IconButton(
          onPressed: controller.togglePasswordVisibility,
          icon: Icon(
            controller.isPasswordVisible.value
                ? AppIcons.eyeSlash
                : AppIcons.eye,
            size: 18,
            color: AppColors.textMutedLight,
          ),
        ),
      ),
    );
  }

  Widget _buildRememberAndForgotRow(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Remember Me Toggle
        Flexible(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => CustomCheckbox(
                  value: controller.rememberMe.value,
                  onChanged: (_) => controller.toggleRememberMe(),
                ),
              ),
              Spacing.s8.w,
              Flexible(
                child: Text(
                  'Remember me',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.r13.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Forgot Password Action
        CustomTextButton(
          text: 'Forgot password?',
          onPressed: () {},
          underline: true,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }

  Widget _buildSubmitButton(BuildContext context) {
    return Obx(
      () => CustomElevatedButton(
        text: 'Log in',
        isLoading: controller.isLoading.value,
        onPressed: controller.onLoginPressed,
        isFullWidth: true,
        height: 48,
      ),
    );
  }

  Widget _buildRequestAccessRow(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            "Don't have an account? ",
            style: AppTypography.r13.copyWith(
              color: AppColors.textSecondaryLight,
              fontWeight: FontWeight.w400,
            ),
          ),
          CustomTextButton(
            text: 'Request access',
            onPressed: () {},
            underline: true,
            fontWeight: FontWeight.w600,
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Right Showcase Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildShowcaseCard(BuildContext context, {required bool isDesktop}) {
    final theme = Theme.of(context);
    final cardDecoration = BoxDecoration(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(
        isDesktop ? AppRadius.panel + 8 : AppRadius.panel,
      ),
    );

    if (isDesktop) {
      return Container(
        margin: const EdgeInsets.only(top: 16, bottom: 16, right: 16, left: 8),
        decoration: cardDecoration,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: _buildShowcaseContent(context),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: cardDecoration,
      child: _buildShowcaseContent(context),
    );
  }

  Widget _buildShowcaseContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildShowcaseHeadline(context),
        Spacing.s32.h,
        _buildPerformanceCard(context),
        Spacing.s24.h,
        _buildTagCloud(context),
      ],
    );
  }

  Widget _buildShowcaseHeadline(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subscriptions, plans and\nrecurring billing in one place.',
          style: AppTypography.h1.copyWith(
            height: 1.25,
            color: theme.colorScheme.onSurface,
          ),
        ),
        Spacing.s12.h,
        Text(
          "See what's active, what's renewing and recurring revenue, without leaving your dashboard.",
          style: AppTypography.r14Relaxed.copyWith(
            fontSize: AppScale.font(13.5),
            color: AppColors.textSecondaryLight,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceCard(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card + 4),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPerformanceHeader(context),
          Spacing.s28.h,
          _buildPerformanceMetricsRow(context),
        ],
      ),
    );
  }

  Widget _buildPerformanceHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            'Subscription Performance',
            overflow: TextOverflow.ellipsis,
            style: AppTypography.h3.copyWith(
              fontSize: AppScale.font(17),
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.lightInputBackground,
            borderRadius: BorderRadius.circular(AppRadius.chip),
          ),
          child: Text(
            'Last 30 Days',
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceMetricsRow(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: LoginController.showcaseMetrics.map((item) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: _buildProgressBarColumn(context, item),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProgressBarColumn(
    BuildContext context,
    ShowcaseMetricItem item,
  ) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 140,
          constraints: const BoxConstraints(maxWidth: 70),
          decoration: BoxDecoration(
            color: AppColors.lightProgressTrack,
            borderRadius: BorderRadius.circular(AppRadius.input),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: item.fillPercent,
            widthFactor: 1.0,
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
            ),
          ),
        ),
        Spacing.s12.h,
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.r12.copyWith(
            color: AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }

  Widget _buildTagCloud(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: LoginController.pillTags
          .map((tag) => _buildPillTag(context, tag))
          .toList(),
    );
  }

  Widget _buildPillTag(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTypography.r12.copyWith(
          fontSize: AppScale.font(12.5),
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _buildCopyrightFooter(BuildContext context) {
    return Text(
      '© 2026 Subsyra. All rights reserved.',
      style: AppTypography.r12.copyWith(
        color: AppColors.textMutedLight,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _buildBrandLogo({required double height}) {
    return Image.asset(
      LoginController.pngLogoAsset,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => SvgPicture.asset(
        LoginController.svgLogoAsset,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
