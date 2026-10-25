import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/login/controllers/login.controller.dart';

/// Clean, modern Login Screen reflecting the visual design language of the Subsyra dashboard reference:
/// light off-white canvas, crisp card surfaces, dark pill button, vibrant amber accents, and metric badges.
class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  static const String primaryLogoAsset = 'assets/logos/subsyra_full_logo_light.png';
  static const String fallbackLogoAsset = 'assests/logos/subsyra_full_logo light.png';

  @override
  Widget build(BuildContext context) {
    // Registers media query listener for browser resize triggers (Layer 1)
    MediaQuery.of(context);

    final bool isDesktop = AppScale.isDesktop;

    return Scaffold(
      backgroundColor: AppColors.lightScaffold,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppScale.pagePaddingHorizontal(),
              vertical: AppScale.sectionPaddingVertical(),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 1160 : 480,
              ),
              child: isDesktop ? _buildDesktopSplitLayout(context) : _buildMobileCardLayout(context),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Desktop Split Layout (Pattern B: Split Direction Reflow)
  // ---------------------------------------------------------------------------
  Widget _buildDesktopSplitLayout(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.lightBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Showcase Panel (Dashboard Previews)
            Expanded(
              flex: 6,
              child: _buildShowcasePanel(context),
            ),

            // Subtle vertical divider line
            Container(
              width: 1,
              color: AppColors.lightBorder,
            ),

            // Right Form Panel
            Expanded(
              flex: 5,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 48),
                child: _buildFormContent(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Mobile / Tablet Card Layout
  // ---------------------------------------------------------------------------
  Widget _buildMobileCardLayout(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppScale.isMobile ? 24 : 36,
        vertical: 36,
      ),
      decoration: BoxDecoration(
        color: AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: _buildFormContent(context),
    );
  }

  // ---------------------------------------------------------------------------
  // Left Showcase Panel (Dashboard Preview Teaser)
  // ---------------------------------------------------------------------------
  Widget _buildShowcasePanel(BuildContext context) {
    return Container(
      color: AppColors.lightScaffold,
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Brand Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildBrandLogo(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.lightBorder, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.shieldCheck,
                      size: 13,
                      color: AppColors.successText,
                    ),
                    Spacing.s6.w,
                    Text(
                      'Enterprise Portal',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          Spacing.s28.h,

          // Catchphrase & Value Proposition
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Intelligent Subscription\n& Billing Infrastructure.',
                style: AppTypography.h1.copyWith(
                  fontSize: 27,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Spacing.s10.h,
              Text(
                'Real-time revenue monitoring, automated invoice generation, and subscriber analytics at enterprise scale.',
                style: AppTypography.r14.copyWith(
                  color: AppColors.textSecondaryLight,
                  height: 1.45,
                ),
              ),
            ],
          ),

          Spacing.s28.h,

          // Miniature Stat Cards (Exact replica of Reference Dashboard Overview Cards)
          Row(
            children: [
              Expanded(
                child: _buildMiniStatCard(
                  icon: AppIcons.revenue,
                  title: 'Total Revenue',
                  value: r'$ 50,000',
                  badgeText: '12%',
                  badgeIsPositive: true,
                ),
              ),
              Spacing.s14.w,
              Expanded(
                child: _buildMiniStatCard(
                  icon: LucideIcons.briefcase,
                  title: 'Subscriptions',
                  value: '95',
                  subValue: '/ 100',
                  badgeText: '25%',
                  badgeIsPositive: false,
                ),
              ),
            ],
          ),

          Spacing.s14.h,

          // Miniature Overall Progress Card (Exact replica of Reference Chart Widget)
          _buildMiniProgressCard(),

          Spacing.s24.h,

          // Security Guarantee Footer
          Row(
            children: [
              const Icon(
                LucideIcons.lock,
                size: 14,
                color: AppColors.textMutedLight,
              ),
              Spacing.s8.w,
              Text(
                'SOC2 Type II Certified • 256-bit SSL Encrypted Session',
                style: AppTypography.r12.copyWith(
                  color: AppColors.textMutedLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Right Form Content
  // ---------------------------------------------------------------------------
  Widget _buildFormContent(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo shown on mobile/tablet cards
          if (!AppScale.isDesktop) ...[
            _buildBrandLogo(height: 26),
            Spacing.s24.h,
          ],

          // Title & Greeting
          Text(
            'Sign In',
            style: AppTypography.h1.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              color: AppColors.textPrimaryLight,
            ),
          ),
          Spacing.s8.h,
          Text(
            'Enter your corporate credentials to access your billing workspace.',
            style: AppTypography.r14.copyWith(
              color: AppColors.textSecondaryLight,
              height: 1.4,
            ),
          ),
          Spacing.s32.h,

          // Email Input Field
          _buildInputFieldLabel('Work Email'),
          Spacing.s8.h,
          TextFormField(
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            style: AppTypography.r14.copyWith(color: AppColors.textPrimaryLight),
            decoration: InputDecoration(
              hintText: 'name@company.com',
              hintStyle: AppTypography.r14.copyWith(color: AppColors.textHintLight),
              fillColor: AppColors.lightInputBackground,
              filled: true,
              prefixIcon: const Icon(
                LucideIcons.mail,
                size: 18,
                color: AppColors.textMutedLight,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primaryDark, width: 1.3),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your corporate email';
              }
              if (!value.contains('@')) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          Spacing.s20.h,

          // Password Input Field
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInputFieldLabel('Password'),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Forgot password?',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.accentOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          Spacing.s8.h,
          Obx(
            () => TextFormField(
              controller: controller.passwordController,
              obscureText: !controller.isPasswordVisible.value,
              style: AppTypography.r14.copyWith(color: AppColors.textPrimaryLight),
              decoration: InputDecoration(
                hintText: '••••••••••••',
                hintStyle: AppTypography.r14.copyWith(color: AppColors.textHintLight),
                fillColor: AppColors.lightInputBackground,
                filled: true,
                prefixIcon: const Icon(
                  LucideIcons.lock,
                  size: 18,
                  color: AppColors.textMutedLight,
                ),
                suffixIcon: IconButton(
                  onPressed: controller.togglePasswordVisibility,
                  icon: Icon(
                    controller.isPasswordVisible.value ? LucideIcons.eyeOff : LucideIcons.eye,
                    size: 18,
                    color: AppColors.textMutedLight,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primaryDark, width: 1.3),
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

          // Remember Me Checkbox Row
          _buildRememberMeRow(),
          Spacing.s28.h,

          // Primary Submit Button (Deep Black Pill matching the UI reference active tab)
          _buildSubmitButton(),
          Spacing.s24.h,

          // Divider
          _buildOrDivider(),
          Spacing.s24.h,

          // SSO Enterprise Sign-in Button
          _buildSsoButton(),
          Spacing.s28.h,

          // Footer Sign-up Callout
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "Don't have an enterprise account? ",
                  style: AppTypography.r14.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: Text(
                    'Contact Sales',
                    style: AppTypography.r14.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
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
  // Helper Components
  // ---------------------------------------------------------------------------
  Widget _buildBrandLogo({required double height}) {
    return Image.asset(
      primaryLogoAsset,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Image.asset(
          fallbackLogoAsset,
          height: height,
          fit: BoxFit.contain,
        );
      },
    );
  }

  Widget _buildInputFieldLabel(String label) {
    return Text(
      label,
      style: AppTypography.r14.copyWith(
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimaryLight,
      ),
    );
  }

  Widget _buildRememberMeRow() {
    return InkWell(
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
                  color: controller.rememberMe.value ? AppColors.primaryDark : Colors.transparent,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: controller.rememberMe.value ? AppColors.primaryDark : AppColors.lightBorder,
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
            Spacing.s10.w,
            Text(
              'Remember this device for 30 days',
              style: AppTypography.r12.copyWith(
                color: AppColors.textSecondaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: Obx(
        () => ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.onLoginPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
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
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sign In to Workspace',
                      style: AppTypography.r14.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Spacing.s8.w,
                    const Icon(
                      LucideIcons.arrowRight,
                      size: 16,
                      color: Colors.white,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildOrDivider() {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'or',
            style: AppTypography.r12.copyWith(
              color: AppColors.textMutedLight,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildSsoButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimaryLight,
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.keyRound,
              size: 16,
              color: AppColors.textPrimaryLight,
            ),
            Spacing.s10.w,
            Text(
              'Sign In with Single Sign-On (SSO)',
              style: AppTypography.r14.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Miniature Showcase Dashboard Widgets (Replicating Screenshot Design Language)
  // ---------------------------------------------------------------------------
  Widget _buildMiniStatCard({
    required IconData icon,
    required String title,
    required String value,
    String? subValue,
    required String badgeText,
    required bool badgeIsPositive,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: AppColors.textSecondaryLight,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeIsPositive ? AppColors.successContainer : AppColors.warningContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      badgeIsPositive ? AppIcons.trendUp : LucideIcons.check,
                      size: 11,
                      color: badgeIsPositive ? AppColors.successText : AppColors.warningText,
                    ),
                    Spacing.s4.w,
                    Text(
                      badgeText,
                      style: AppTypography.r10.copyWith(
                        color: badgeIsPositive ? AppColors.successText : AppColors.warningText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Spacing.s12.h,
          Text(
            title,
            style: AppTypography.r12.copyWith(
              color: AppColors.textSecondaryLight,
              fontWeight: FontWeight.w500,
            ),
          ),
          Spacing.s4.h,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: AppTypography.h2.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subValue != null) ...[
                Spacing.s4.w,
                Text(
                  subValue,
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textMutedLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Overall Progress',
                style: AppTypography.r14.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightInputBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'All',
                      style: AppTypography.r12.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryLight,
                      ),
                    ),
                    Spacing.s4.w,
                    const Icon(
                      LucideIcons.chevronDown,
                      size: 12,
                      color: AppColors.textSecondaryLight,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Spacing.s20.h,

          // 4 Vertical Bars mimicking the screenshot chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBarColumn(height: 70, fillPercent: 0.60, percentText: '60%', statusText: 'Ongoing'),
              _buildBarColumn(height: 70, fillPercent: 0.30, percentText: '30%', statusText: 'Pending'),
              _buildBarColumn(height: 70, fillPercent: 0.87, percentText: '87%', statusText: 'Completed'),
              _buildBarColumn(height: 70, fillPercent: 0.11, percentText: '11%', statusText: 'Pending'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBarColumn({
    required double height,
    required double fillPercent,
    required String percentText,
    required String statusText,
  }) {
    return Column(
      children: [
        Container(
          width: 32,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.lightProgressTrack,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: fillPercent,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.accentOrange,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        Spacing.s8.h,
        Text(
          percentText,
          style: AppTypography.r12.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryLight,
          ),
        ),
        Text(
          statusText,
          style: AppTypography.r10.copyWith(
            color: AppColors.textMutedLight,
          ),
        ),
      ],
    );
  }
}
