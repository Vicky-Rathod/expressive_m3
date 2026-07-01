import 'package:flutter/material.dart';

/// Material 3 baseline type scale (the `md.sys.typescale.*` tokens).
///
/// Values are the authoritative M3 (2021) metrics — identical to Flutter's own
/// `Typography.englishLike2021` and to the Compose `TypeScaleTokens`: per-role
/// **size**, **weight**, **tracking** (letter-spacing) and **line-height** (as
/// a `height` multiplier = lineHeight ÷ size), with
/// `TextLeadingDistribution.even` so the half-leading is balanced top/bottom
/// (the M3 / web bounding-box leading model).
///
/// Styles deliberately keep `inherit: true` and carry no colour: the colour is
/// resolved from the `ColorScheme` by `ThemeData`, and the font family is
/// applied by the app (e.g. `GoogleFonts`). Per-element emphasis uses
/// `EmphasizedTextTheme`.
///
/// Readability ratios baked into the heights: larger type (display/headline/
/// title) sits at ~1.12–1.33×; body/label at ~1.33–1.5×.
class ExpressiveTextTheme {
  const ExpressiveTextTheme._();

  /// Shared `even` leading so every role balances half-leading identically.
  static const TextLeadingDistribution _leading = TextLeadingDistribution.even;

  /// Tabular (monospaced) figures — fixed-advance digits so values that change
  /// (counters, clocks, IDs) don't reflow. Apply via [ExpressiveTextStyleX.tabular].
  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// A slashed zero (`0` ≠ `O`) — for typed identifiers.
  static const List<FontFeature> slashedZeroFeature = <FontFeature>[
    FontFeature.slashedZero(),
  ];

  /// Tabular figures + slashed zero — for numeric identifiers (plates, VINs,
  /// serial/phone numbers): stable digit width and an unambiguous zero.
  static const List<FontFeature> numericIdFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
    FontFeature.slashedZero(),
  ];

  static const TextTheme base = TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      height: 1.12,
      leadingDistribution: _leading,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.16,
      leadingDistribution: _leading,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.22,
      leadingDistribution: _leading,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.25,
      leadingDistribution: _leading,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.29,
      leadingDistribution: _leading,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.33,
      leadingDistribution: _leading,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.27,
      leadingDistribution: _leading,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      height: 1.50,
      leadingDistribution: _leading,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
      leadingDistribution: _leading,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      height: 1.50,
      leadingDistribution: _leading,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.43,
      leadingDistribution: _leading,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.33,
      leadingDistribution: _leading,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
      leadingDistribution: _leading,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.33,
      leadingDistribution: _leading,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.45,
      leadingDistribution: _leading,
    ),
  );
}

/// Ergonomic typography transforms that map onto M3 guidance.
extension ExpressiveTextStyleX on TextStyle {
  /// Tabular/monospaced figures — for any value that updates in place
  /// (counters, timestamps, progress) so it never reflows. M3 "applying type":
  /// use tabular figures wherever numerals change.
  TextStyle get tabular =>
      copyWith(fontFeatures: ExpressiveTextTheme.tabularFigures);

  /// A **slashed zero** so `0` never reads as `O` — for typed identifiers
  /// where tabular spacing isn't needed.
  TextStyle get slashedZero =>
      copyWith(fontFeatures: ExpressiveTextTheme.slashedZeroFeature);

  /// Numeric **identifiers** — tabular figures **and** a slashed zero. Use for
  /// plates/registrations, VINs, serial numbers, phone numbers: fixed digit
  /// advance + an unambiguous `0`.
  TextStyle get numericId =>
      copyWith(fontFeatures: ExpressiveTextTheme.numericIdFeatures);

  /// Hyperlink treatment — the given [color] plus an underline, per M3 link
  /// guidance (pass `colorScheme.primary`, or `tertiary` to de-emphasise).
  TextStyle asLink(Color color) => copyWith(
        color: color,
        decoration: TextDecoration.underline,
        decorationColor: color,
      );
}
