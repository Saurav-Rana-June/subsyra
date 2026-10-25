import 'package:flutter/material.dart';

/// Convenient BuildContext extensions for rapid and clean UI construction.
extension BuildContextExtensions on BuildContext {
  /// Theme data shortcut
  ThemeData get theme => Theme.of(this);

  /// ColorScheme shortcut
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// TextTheme shortcut
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// MediaQuery data
  MediaQueryData get mediaQuery => MediaQuery.of(this);

  /// Screen width
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Screen height
  double get screenHeight => MediaQuery.of(this).size.height;

  /// Check if dark mode is active in the current theme
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
