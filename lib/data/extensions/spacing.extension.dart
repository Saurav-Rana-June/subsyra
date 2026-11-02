import 'package:flutter/material.dart';
import 'package:subsyra/data/enums/spacing.enum.dart';

/// Extension on [Spacing] to easily generate [SizedBox] gaps and [EdgeInsets].
extension SpacingWidgetExtension on Spacing {
  /// Vertical spacing widget: `Spacing.s16.h`
  Widget get h => SizedBox(height: value);

  /// Horizontal spacing widget: `Spacing.s16.w`
  Widget get w => SizedBox(width: value);

  /// All sides padding: `Spacing.s16.all`
  EdgeInsets get all => EdgeInsets.all(value);

  /// Symmetric horizontal padding: `Spacing.s16.horizontal`
  EdgeInsets get horizontal => EdgeInsets.symmetric(horizontal: value);

  /// Symmetric vertical padding: `Spacing.s16.vertical`
  EdgeInsets get vertical => EdgeInsets.symmetric(vertical: value);
}

/// Extension on [num] to easily create sized box gaps.
extension SpacingBoxExtension on num {
  /// Vertical gap with height equal to this value.
  Widget get gapH => SizedBox(height: toDouble());

  /// Horizontal gap with width equal to this value.
  Widget get gapW => SizedBox(width: toDouble());

  /// Padding for all sides.
  EdgeInsets get allPadding => EdgeInsets.all(toDouble());

  /// Horizontal padding.
  EdgeInsets get horizontalPadding =>
      EdgeInsets.symmetric(horizontal: toDouble());

  /// Vertical padding.
  EdgeInsets get verticalPadding => EdgeInsets.symmetric(vertical: toDouble());
}
