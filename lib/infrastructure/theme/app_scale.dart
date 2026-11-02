import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Centralized breakpoint-aware scaling engine for Flutter Web, Desktop, and Mobile.
///
/// Implements the 4-layer hybrid responsive architecture specified in RESPONSIVE_DESIGN_SYSTEM.md.
/// Includes graceful fallback handling when invoked prior to ScreenUtil binding.
abstract final class AppScale {
  static double get _width {
    try {
      return ScreenUtil().screenWidth;
    } catch (_) {
      return 1440.0; // Desktop reference canvas fallback
    }
  }

  static double get _height {
    try {
      return ScreenUtil().screenHeight;
    } catch (_) {
      return 1024.0; // Desktop reference canvas fallback
    }
  }

  // ---------------------------------------------------------------------------
  // Screen Dimensions
  // ---------------------------------------------------------------------------
  static double get screenWidth => _width;
  static double get screenHeight => _height;

  // ---------------------------------------------------------------------------
  // Breakpoint Gates
  // ---------------------------------------------------------------------------
  /// Mobile breakpoint: width < 600px
  static bool get isMobile => _width < 600;

  /// Tablet breakpoint: 600px <= width <= 1024px
  static bool get isTablet => _width >= 600 && _width <= 1024;

  /// Desktop breakpoint: width > 1024px
  static bool get isDesktop => _width > 1024;

  // ---------------------------------------------------------------------------
  // Typography Scaling (Clamped & Continuous Interpolation)
  // ---------------------------------------------------------------------------
  /// Scales typography smoothly preventing abrupt text popping on browser window resize.
  static double font(double size) {
    try {
      if (isMobile) {
        final double scale = ScreenUtil().scaleText;
        final double t = (_width - 320) / (600 - 320);
        final double adaptedScale = (0.90 + t * (0.96 - 0.90)).clamp(
          0.90,
          0.96,
        );
        return ScreenUtil().setSp(
          size * (adaptedScale / scale.clamp(0.001, double.infinity)),
        );
      } else if (isTablet) {
        final double scale = ScreenUtil().scaleText;
        final double t = (_width - 600) / (1024 - 600);
        final double adaptedScale = (0.96 + t * (1.00 - 0.96)).clamp(
          0.96,
          1.00,
        );
        return ScreenUtil().setSp(
          size * (adaptedScale / scale.clamp(0.001, double.infinity)),
        );
      } else {
        // Desktop / Web scaling clamped between 1.0x and 1.12x
        return size * (_width / 1440).clamp(1.0, 1.12);
      }
    } catch (_) {
      return size;
    }
  }

  // Pre-configured text scale shortcuts
  static double displayLarge() => font(48);
  static double displayMedium() => font(32);
  static double headline() => font(24);
  static double title() => font(18);
  static double body() => font(14);
  static double caption() => font(12);

  // ---------------------------------------------------------------------------
  // Icon Scaling
  // ---------------------------------------------------------------------------
  /// Scales icons cleanly across mobile, tablet, and desktop viewports.
  static double icon(double size) {
    try {
      if (isMobile) {
        final double t = (_width - 320) / (600 - 320);
        final double adaptedScale = (0.80 + t * (0.90 - 0.80)).clamp(
          0.78,
          0.95,
        );
        return size * adaptedScale;
      }
      if (isTablet) return size + 2;
      return size * (_width / 1440).clamp(0.95, 1.08);
    } catch (_) {
      return size;
    }
  }

  // ---------------------------------------------------------------------------
  // Dampened Dimensional Scaling (Width, Height, Radius)
  // ---------------------------------------------------------------------------
  /// Dampened horizontal width scaling.
  static double w(double size) {
    try {
      final double scale = ScreenUtil().scaleWidth;
      double adaptedScale;
      if (isDesktop) {
        adaptedScale = scale;
      } else if (isTablet) {
        final t = (_width - 600) / (1024 - 600);
        adaptedScale = 0.85 + t * (1.0 - 0.85);
      } else {
        final t = (_width - 320) / (600 - 320);
        adaptedScale = (0.65 + t * (0.85 - 0.65)).clamp(0.65, 0.90);
      }
      return ScreenUtil().setWidth(
        size * (adaptedScale / scale.clamp(0.001, double.infinity)),
      );
    } catch (_) {
      return size;
    }
  }

  /// Dampened vertical height scaling.
  static double h(double size) {
    try {
      final double scale = ScreenUtil().scaleHeight;
      double adaptedScale;
      if (isDesktop) {
        adaptedScale = scale;
      } else if (isTablet) {
        final t = (_width - 600) / (1024 - 600);
        adaptedScale = 0.80 + t * (0.95 - 0.80);
      } else {
        final t = (_width - 320) / (600 - 320);
        adaptedScale = (0.60 + t * (0.80 - 0.60)).clamp(0.60, 0.85);
      }
      return ScreenUtil().setHeight(
        size * (adaptedScale / scale.clamp(0.001, double.infinity)),
      );
    } catch (_) {
      return size;
    }
  }

  /// Dampened corner radius scaling.
  static double r(double size) {
    try {
      final double scale = ScreenUtil().scaleWidth;
      double adaptedScale;
      if (isDesktop) {
        adaptedScale = scale.clamp(0.9, 1.0);
      } else if (isTablet) {
        adaptedScale = 0.9;
      } else {
        adaptedScale = 0.8;
      }
      return ScreenUtil().radius(
        size * (adaptedScale / scale.clamp(0.001, double.infinity)),
      );
    } catch (_) {
      return size;
    }
  }

  // ---------------------------------------------------------------------------
  // Universal Layout Spacing & Max Bounds
  // ---------------------------------------------------------------------------
  /// Responsive horizontal page padding.
  static double pagePaddingHorizontal() {
    if (isMobile) return 16;
    if (isTablet) return 20;
    return 24;
  }

  /// Responsive vertical section padding.
  static double sectionPaddingVertical() {
    if (isMobile) return 24;
    if (isTablet) return 32;
    return 36;
  }

  /// Responsive hero padding.
  static double heroPaddingVertical() {
    if (isMobile) return 36;
    if (isTablet) return 48;
    return 60;
  }

  /// Max content width to prevent stretching across 2K/4K displays.
  static double contentMaxWidth() {
    if (isMobile) return _width;
    if (isTablet) return 920;
    return 1440;
  }

  /// Top navigation spacer for headers.
  static double navTopSpacer() {
    if (isMobile) return 72;
    return 80;
  }

  /// Sidebar width for desktop dashboards (collapsed vs expanded).
  static double sidebarWidth({bool isCollapsed = false}) {
    if (isMobile) return 0;
    return isCollapsed ? 76.0 : 250.0;
  }

  /// Top navbar height.
  static double topNavbarHeight() {
    return isMobile ? 60.0 : 70.0;
  }
}
