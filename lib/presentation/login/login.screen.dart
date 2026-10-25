import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';

/// Pixel-perfect Login Screen matching the Subsyra Web reference design:
/// - Pure white left panel with brand logo, centered "Welcome back" login form, and copyright footer.
/// - Large soft-grey rounded showcase card on the right displaying "Projects, time and resources in one place",
///   the "Overall Progress" card with 4 orange metric bars, and pill tag cloud.
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  static const String primarySvgLogoAsset =
      'assets/logos/subsyra_full_ logo.svg';
  static const String fallbackSvgLogoAsset =
      'assests/logos/subsyra_full_ logo.svg';
  static const String fallbackPngLogoAsset =
      'assets/logos/subsyra_full_logo_light.png';

  @override
  Widget build(BuildContext context) {
    // Listen to media query changes for reactive resizing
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
  // Desktop Split Layout
  // ---------------------------------------------------------------------------
  Widget _buildDesktopLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left Column: Logo + Form + Copyright
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Brand Logo
                _buildBrandLogo(height: 60),

                // Centered Form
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

                // Footer Copyright
                Text(
                  '© 2026 Subsyra. All rights reserved.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Right Column: Rounded Hero Showcase Card
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.only(
              top: 16,
              bottom: 16,
              right: 16,
              left: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F5F7),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _buildShowcaseContent(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Mobile / Tablet Responsive Layout
  // ---------------------------------------------------------------------------
  Widget _buildMobileTabletLayout(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: AppScale.isMobile ? 20 : 36,
        vertical: 28,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo
              _buildBrandLogo(height: 28),
              Spacing.s32.h,

              // Form
              _buildLoginForm(context),
              Spacing.s40.h,

              // Showcase Panel in rounded grey container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F5F7),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: _buildShowcaseContent(context),
              ),
              Spacing.s32.h,

              // Footer
              Center(
                child: Text(
                  '© 2026 Subsyra. All rights reserved.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF9CA3AF),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Left Login Form Component
  // ---------------------------------------------------------------------------
  Widget _buildLoginForm(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // "Welcome back" Title
          Text(
            'Welcome back',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              color: const Color(0xFF111827),
            ),
          ),
          Spacing.s8.h,

          // Subtitle
          Text(
            'Log in with your email and password to continue to your dashboard.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF6B7280),
              height: 1.45,
            ),
          ),
          Spacing.s28.h,

          // Email Field Label
          _buildFieldLabel('Email'),
          Spacing.s8.h,

          // Email Input
          TextFormField(
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF111827),
            ),
            decoration: InputDecoration(
              hintText: 'name@company.com',
              hintStyle: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF9CA3AF),
              ),
              fillColor: const Color(0xFFF3F4F6),
              filled: true,
              prefixIcon: const Icon(
                LucideIcons.mail,
                size: 18,
                color: Color(0xFF9CA3AF),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: Color(0xFF111827),
                  width: 1.2,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your email';
              }
              if (!value.contains('@')) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          Spacing.s20.h,

          // Password Field Label
          _buildFieldLabel('Password'),
          Spacing.s8.h,

          // Password Input with Eye Visibility Toggle
          Obx(
            () => TextFormField(
              controller: controller.passwordController,
              obscureText: !controller.isPasswordVisible.value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF111827),
              ),
              decoration: InputDecoration(
                hintText: 'Enter your password',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF9CA3AF),
                ),
                fillColor: const Color(0xFFF3F4F6),
                filled: true,
                prefixIcon: const Icon(
                  LucideIcons.lock,
                  size: 18,
                  color: Color(0xFF9CA3AF),
                ),
                suffixIcon: IconButton(
                  onPressed: controller.togglePasswordVisibility,
                  icon: Icon(
                    controller.isPasswordVisible.value
                        ? LucideIcons.eyeOff
                        : LucideIcons.eye,
                    size: 18,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: Color(0xFF111827),
                    width: 1.2,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
          ),
          Spacing.s16.h,

          // Remember Me + Forgot Password Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Remember Me Checkbox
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

              // Forgot password? Link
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
          ),
          Spacing.s24.h,

          // Solid Black Log in Button
          SizedBox(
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
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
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
          ),
          Spacing.s24.h,

          // Don't have an account? Request access
          Center(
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
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Right Showcase Component (Headline, Progress Card, and Tag Cloud)
  // ---------------------------------------------------------------------------
  Widget _buildShowcaseContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Headline
        Text(
          'Projects, time and\nresources in one place.',
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            height: 1.25,
            letterSpacing: -0.5,
            color: const Color(0xFF111827),
          ),
        ),
        Spacing.s12.h,

        // Subtitle
        Text(
          "See what's ongoing, what's pending and what's done, without leaving your dashboard.",
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF6B7280),
            height: 1.45,
          ),
        ),
        Spacing.s32.h,

        // White "Overall Progress" Card
        Container(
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
              // Card Header: Overall Progress + Last 30 Days Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'Overall Progress',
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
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
              ),
              Spacing.s28.h,

              // 4 Progress Columns (Ongoing ~55%, Pending ~30%, Completed ~85%, Overdue ~12%)
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _buildProgressBarColumn(
                      label: 'Ongoing',
                      fillPercent: 0.55,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildProgressBarColumn(
                      label: 'Pending',
                      fillPercent: 0.30,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildProgressBarColumn(
                      label: 'Completed',
                      fillPercent: 0.85,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildProgressBarColumn(
                      label: 'Overdue',
                      fillPercent: 0.12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Spacing.s24.h,

        // Pill Tag Cloud
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildPillTag('Projects'),
            _buildPillTag('Time Log'),
            _buildPillTag('Resources Mgmt'),
            _buildPillTag('Project Templates'),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Metric Bar Column
  // ---------------------------------------------------------------------------
  Widget _buildProgressBarColumn({
    required String label,
    required double fillPercent,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Track & Orange Fill
        Container(
          height: 140,
          constraints: const BoxConstraints(maxWidth: 70),
          decoration: BoxDecoration(
            color: const Color(0xFFECEEF1),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: fillPercent,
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

        // Label below bar
        Text(
          label,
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

  // ---------------------------------------------------------------------------
  // Pill Tag Widget
  // ---------------------------------------------------------------------------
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

  // ---------------------------------------------------------------------------
  // Helper Widgets
  // ---------------------------------------------------------------------------
  Widget _buildBrandLogo({required double height}) {
    return SvgPicture.asset(
      primarySvgLogoAsset,
      height: height,
      fit: BoxFit.contain,
      placeholderBuilder: (context) => Image.asset(
        fallbackPngLogoAsset,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF1F2937),
      ),
    );
  }
}
