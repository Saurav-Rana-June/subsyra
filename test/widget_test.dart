import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';
import 'package:subsyra/data/extensions/spacing.extension.dart';
import 'package:subsyra/infrastructure/environment/environment.dart';
import 'package:subsyra/infrastructure/theme/app_colors.dart';
import 'package:subsyra/infrastructure/theme/app_scale.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Subsyra Responsive Design System & Utilities Tests', () {
    test('Spacing tokens and extensions produce precise dimensions and widgets', () {
      expect(Spacing.s2.value, 2.0);
      expect(Spacing.s4.value, 4.0);
      expect(Spacing.s8.value, 8.0);
      expect(Spacing.s12.value, 12.0);
      expect(Spacing.s16.value, 16.0);
      expect(Spacing.s20.value, 20.0);
      expect(Spacing.s24.value, 24.0);
      expect(Spacing.s32.value, 32.0);

      final gapHeight = Spacing.s16.h;
      expect(gapHeight, isA<SizedBox>());
      expect((gapHeight as SizedBox).height, 16.0);

      final gapWidth = Spacing.s24.w;
      expect(gapWidth, isA<SizedBox>());
      expect((gapWidth as SizedBox).width, 24.0);

      final paddingAll = Spacing.s16.all;
      expect(paddingAll, const EdgeInsets.all(16.0));

      final paddingH = Spacing.s12.horizontal;
      expect(paddingH, const EdgeInsets.symmetric(horizontal: 12.0));

      final paddingV = Spacing.s8.vertical;
      expect(paddingV, const EdgeInsets.symmetric(vertical: 8.0));
    });

    test('Num spacing extensions produce valid SizedBox gaps and paddings', () {
      final gapH = 14.gapH;
      expect(gapH, isA<SizedBox>());
      expect((gapH as SizedBox).height, 14.0);

      final gapW = 22.gapW;
      expect(gapW, isA<SizedBox>());
      expect((gapW as SizedBox).width, 22.0);

      expect(16.allPadding, const EdgeInsets.all(16.0));
      expect(20.horizontalPadding, const EdgeInsets.symmetric(horizontal: 20.0));
      expect(10.verticalPadding, const EdgeInsets.symmetric(vertical: 10.0));
    });

    test('AppColors color tokens accurately reflect UI reference palette', () {
      // Primary & Brand Tokens
      expect(AppColors.primaryDark, const Color(0xFF0A0A0A));
      expect(AppColors.primaryCharcoal, const Color(0xFF18181B));
      expect(AppColors.accentOrange, const Color(0xFFFF9A2E));

      // Light Theme Canvas & Surfaces
      expect(AppColors.lightScaffold, const Color(0xFFF7F8FA));
      expect(AppColors.lightSurface, const Color(0xFFFFFFFF));
      expect(AppColors.lightBorder, const Color(0xFFE9EAEE));
      expect(AppColors.lightInputBackground, const Color(0xFFF3F4F6));

      // Dark Theme Surfaces
      expect(AppColors.darkScaffold, const Color(0xFF0D0F12));
      expect(AppColors.darkSurface, const Color(0xFF16191E));

      // Semantic Status Tokens
      expect(AppColors.successText, const Color(0xFF15803D));
      expect(AppColors.successContainer, const Color(0xFFE8F8EE));
      expect(AppColors.warningText, const Color(0xFFC2410C));
      expect(AppColors.warningContainer, const Color(0xFFFFF0E6));
      expect(AppColors.dangerText, const Color(0xFFB91C1C));
      expect(AppColors.dangerContainer, const Color(0xFFFDE8E8));
    });

    test('AppScale responsive engine provides fallback defaults safely', () {
      expect(AppScale.screenWidth, 1440.0);
      expect(AppScale.screenHeight, 1024.0);
      expect(AppScale.isDesktop, true);
      expect(AppScale.isMobile, false);
      expect(AppScale.isTablet, false);

      expect(AppScale.font(16), 16.0);
      expect(AppScale.icon(24), 24.0);
      expect(AppScale.w(100), 100.0);
      expect(AppScale.h(50), 50.0);
      expect(AppScale.r(16), 16.0);

      expect(AppScale.contentMaxWidth(), 1440.0);
      expect(AppScale.pagePaddingHorizontal(), 24.0);
      expect(AppScale.sectionPaddingVertical(), 36.0);
      expect(AppScale.sidebarWidth(isCollapsed: false), 250.0);
      expect(AppScale.sidebarWidth(isCollapsed: true), 76.0);
      expect(AppScale.topNavbarHeight(), 70.0);
    });

    test('Environment configuration resolves properly', () {
      expect(Environment.activeEnv, EnvironmentType.dev);
      expect(Environment.baseUrl, 'http://127.0.0.1:8000/api/v1');
    });

    test('Brand logo assets exist and can be loaded from bundle', () async {
      final ByteData primaryData =
          await rootBundle.load('assests/logos/subsyra_full_logo light.png');
      expect(primaryData.lengthInBytes, greaterThan(0));

      final ByteData fallbackData =
          await rootBundle.load('assets/logos/subsyra_full_logo_light.png');
      expect(fallbackData.lengthInBytes, greaterThan(0));

      final ByteData svgData =
          await rootBundle.load('assets/logos/subsyra_full_ logo.svg');
      expect(svgData.lengthInBytes, greaterThan(0));
    });
  });
}
