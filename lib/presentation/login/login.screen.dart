import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';
import 'package:subsyra/presentation/widgets/widgets.dart';

/// Pixel-perfect Login Screen matching the Subsyra Web reference design.
///
/// Follows Clean Architecture and the screen clean code rule:
/// contains purely declarative UI broken into focused, reusable helper methods.
/// All state, validation, and showcase data are owned by [LoginController].
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  /// Backwards-compatible aliases for brand logo asset paths
  static const String svgLogoAsset = LoginController.svgLogoAsset;
  static const String pngLogoAsset = LoginController.pngLogoAsset;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bool isDesktop = mediaQuery.size.width > 1024;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isDesktop
            ? _buildDesktopLayout(context)
            : _buildMobileTabletLayout(context),
      ),
    );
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
                _buildCopyrightFooter(),
              ],
            ),
          ),
        ),

        // Right Column: Showcase Card
        Expanded(
          flex: 6,
          child: _buildShowcaseCard(context, isDesktop: true),
        ),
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
              Center(child: _buildCopyrightFooter()),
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
          _buildFormHeader(),
          Spacing.s28.h,
          _buildEmailField(),
          Spacing.s20.h,
          _buildPasswordField(),
          Spacing.s16.h,
          _buildRememberAndForgotRow(),
          Spacing.s24.h,
          _buildSubmitButton(),
          Spacing.s24.h,
          _buildRequestAccessRow(),
        ],
      ),
    );
  }

  Widget _buildFormHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
            color: const Color(0xFF111827),
          ),
        ),
        Spacing.s8.h,
        Text(
          'Log in with your email and password to continue to your dashboard.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return CustomTextField(
      label: 'Email',
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      hintText: 'name@company.com',
      prefixIconData: AppIcons.email,
      validator: controller.validateEmail,
    );
  }

  Widget _buildPasswordField() {
    return Obx(
      () => CustomTextField(
        label: 'Password',
        controller: controller.passwordController,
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
            color: const Color(0xFF9CA3AF),
          ),
        ),
        validator: controller.validatePassword,
      ),
    );
  }

  Widget _buildRememberAndForgotRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Remember Me Toggle
        Flexible(
          child: InkWell(
            onTap: controller.toggleRememberMe,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: controller.rememberMe.value
                            ? const Color(0xFF111827)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: controller.rememberMe.value
                              ? const Color(0xFF111827)
                              : const Color(0xFFD1D5DB),
                          width: 1.5,
                        ),
                      ),
                      child: controller.rememberMe.value
                          ? const Icon(
                              Icons.check,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                  Spacing.s8.w,
                  Flexible(
                    child: Text(
                      'Remember me',
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        color: const Color(0xFF374151),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Forgot Password Action
        InkWell(
          onTap: () {},
          child: Text(
            'Forgot password?',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: const Color(0xFF111827),
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Obx(
        () => ElevatedButton(
          onPressed: controller.isLoading.value
              ? null
              : controller.onLoginPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF111827),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: controller.isLoading.value
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  'Log in',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildRequestAccessRow() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            "Don't have an account? ",
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: const Color(0xFF6B7280),
            ),
          ),
          InkWell(
            onTap: () {},
            child: Text(
              'Request access',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: const Color(0xFF111827),
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Right Showcase Helper Methods
  // ---------------------------------------------------------------------------
  Widget _buildShowcaseCard(BuildContext context, {required bool isDesktop}) {
    final cardDecoration = BoxDecoration(
      color: const Color(0xFFF4F5F7),
      borderRadius: BorderRadius.circular(isDesktop ? 32 : 24),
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
        _buildShowcaseHeadline(),
        Spacing.s32.h,
        _buildPerformanceCard(),
        Spacing.s24.h,
        _buildTagCloud(),
      ],
    );
  }

  Widget _buildShowcaseHeadline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Subscriptions, plans and\nrecurring billing in one place.',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            height: 1.25,
            letterSpacing: -0.5,
            color: const Color(0xFF111827),
          ),
        ),
        Spacing.s12.h,
        Text(
          "See what's active, what's renewing and recurring revenue, without leaving your dashboard.",
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF6B7280),
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPerformanceHeader(),
          Spacing.s28.h,
          _buildPerformanceMetricsRow(),
        ],
      ),
    );
  }

  Widget _buildPerformanceHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            'Subscription Performance',
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Last 30 Days',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceMetricsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: LoginController.showcaseMetrics.map((item) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: _buildProgressBarColumn(item),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildProgressBarColumn(ShowcaseMetricItem item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 140,
          constraints: const BoxConstraints(maxWidth: 70),
          decoration: BoxDecoration(
            color: const Color(0xFFECEEF1),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: item.fillPercent,
            widthFactor: 1.0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFA8C16),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Spacing.s12.h,
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTagCloud() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: LoginController.pillTags.map(_buildPillTag).toList(),
    );
  }

  Widget _buildPillTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildCopyrightFooter() {
    return Text(
      '© 2026 Subsyra. All rights reserved.',
      style: GoogleFonts.poppins(
        fontSize: 12,
        color: const Color(0xFF9CA3AF),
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
