/// Spacing design tokens for the Subsyra design system.
///
/// Use [Spacing] for all gaps, paddings, and margins instead of hardcoded numbers.
enum Spacing {
  s2(2.0),
  s4(4.0),
  s6(6.0),
  s8(8.0),
  s10(10.0),
  s12(12.0),
  s14(14.0),
  s16(16.0),
  s20(20.0),
  s24(24.0),
  s28(28.0),
  s32(32.0),
  s40(40.0),
  s48(48.0),
  s56(56.0),
  s64(64.0),
  s80(80.0);

  const Spacing(this.value);

  final double value;
}
