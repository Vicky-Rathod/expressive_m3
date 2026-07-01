import 'package:flutter/material.dart';

/// The Material 3 **emphasized** type scale (`md.sys.typescale.emphasized.*`).
///
/// M3 ships a parallel emphasized set with the *same size and line-height* as
/// the baseline roles but **one weight step heavier** plus small tracking
/// tweaks: Regular→Medium for display/headline/title-large/body, and
/// Medium→Bold for label (all) and title-medium/small. Use it for the one
/// element on a screen that should carry extra weight (a key title, an active
/// label, a CTA) — via `Theme.of(context).extension<EmphasizedTextTheme>()` or
/// the `context.emphasizedText` getter below.
///
/// Flutter has no `TextTheme` slots for these, so this is a [ThemeExtension].
/// Build it from the resolved (font-applied) baseline via [EmphasizedTextTheme.of]
/// so it inherits the app's family and the M3 metrics, then applies only the
/// weight + tracking deltas. Register it in
/// `ThemeData(extensions: [EmphasizedTextTheme.of(textTheme)])`.
@immutable
class EmphasizedTextTheme extends ThemeExtension<EmphasizedTextTheme> {
  const EmphasizedTextTheme({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });

  /// Derives the emphasized scale from a resolved baseline [TextTheme]
  /// (the same family/metrics), applying the M3 emphasized weight + tracking
  /// deltas. Sizes, line-heights and leading are inherited unchanged.
  factory EmphasizedTextTheme.of(TextTheme base) {
    const medium = FontWeight.w500;
    const bold = FontWeight.w700;
    TextStyle e(TextStyle? s, FontWeight weight, double tracking) =>
        (s ?? const TextStyle()).copyWith(
          fontWeight: weight,
          letterSpacing: tracking,
        );
    return EmphasizedTextTheme(
      displayLarge: e(base.displayLarge, medium, 0),
      displayMedium: e(base.displayMedium, medium, 0),
      displaySmall: e(base.displaySmall, medium, 0),
      headlineLarge: e(base.headlineLarge, medium, 0),
      headlineMedium: e(base.headlineMedium, medium, 0),
      headlineSmall: e(base.headlineSmall, medium, 0),
      titleLarge: e(base.titleLarge, medium, 0),
      titleMedium: e(base.titleMedium, bold, 0.15),
      titleSmall: e(base.titleSmall, bold, 0.1),
      bodyLarge: e(base.bodyLarge, medium, 0.15),
      bodyMedium: e(base.bodyMedium, medium, 0.25),
      bodySmall: e(base.bodySmall, medium, 0.4),
      labelLarge: e(base.labelLarge, bold, 0.1),
      labelMedium: e(base.labelMedium, bold, 0.5),
      labelSmall: e(base.labelSmall, bold, 0.5),
    );
  }

  final TextStyle displayLarge, displayMedium, displaySmall;
  final TextStyle headlineLarge, headlineMedium, headlineSmall;
  final TextStyle titleLarge, titleMedium, titleSmall;
  final TextStyle bodyLarge, bodyMedium, bodySmall;
  final TextStyle labelLarge, labelMedium, labelSmall;

  @override
  EmphasizedTextTheme copyWith({
    TextStyle? displayLarge,
    TextStyle? displayMedium,
    TextStyle? displaySmall,
    TextStyle? headlineLarge,
    TextStyle? headlineMedium,
    TextStyle? headlineSmall,
    TextStyle? titleLarge,
    TextStyle? titleMedium,
    TextStyle? titleSmall,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? bodySmall,
    TextStyle? labelLarge,
    TextStyle? labelMedium,
    TextStyle? labelSmall,
  }) {
    return EmphasizedTextTheme(
      displayLarge: displayLarge ?? this.displayLarge,
      displayMedium: displayMedium ?? this.displayMedium,
      displaySmall: displaySmall ?? this.displaySmall,
      headlineLarge: headlineLarge ?? this.headlineLarge,
      headlineMedium: headlineMedium ?? this.headlineMedium,
      headlineSmall: headlineSmall ?? this.headlineSmall,
      titleLarge: titleLarge ?? this.titleLarge,
      titleMedium: titleMedium ?? this.titleMedium,
      titleSmall: titleSmall ?? this.titleSmall,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyMedium: bodyMedium ?? this.bodyMedium,
      bodySmall: bodySmall ?? this.bodySmall,
      labelLarge: labelLarge ?? this.labelLarge,
      labelMedium: labelMedium ?? this.labelMedium,
      labelSmall: labelSmall ?? this.labelSmall,
    );
  }

  @override
  EmphasizedTextTheme lerp(
    ThemeExtension<EmphasizedTextTheme>? other,
    double t,
  ) {
    if (other is! EmphasizedTextTheme) return this;
    return EmphasizedTextTheme(
      displayLarge: TextStyle.lerp(displayLarge, other.displayLarge, t)!,
      displayMedium: TextStyle.lerp(displayMedium, other.displayMedium, t)!,
      displaySmall: TextStyle.lerp(displaySmall, other.displaySmall, t)!,
      headlineLarge: TextStyle.lerp(headlineLarge, other.headlineLarge, t)!,
      headlineMedium: TextStyle.lerp(headlineMedium, other.headlineMedium, t)!,
      headlineSmall: TextStyle.lerp(headlineSmall, other.headlineSmall, t)!,
      titleLarge: TextStyle.lerp(titleLarge, other.titleLarge, t)!,
      titleMedium: TextStyle.lerp(titleMedium, other.titleMedium, t)!,
      titleSmall: TextStyle.lerp(titleSmall, other.titleSmall, t)!,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t)!,
      bodySmall: TextStyle.lerp(bodySmall, other.bodySmall, t)!,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t)!,
      labelMedium: TextStyle.lerp(labelMedium, other.labelMedium, t)!,
      labelSmall: TextStyle.lerp(labelSmall, other.labelSmall, t)!,
    );
  }
}

/// Ergonomic access to the emphasized scale: `context.emphasizedText.titleLarge`.
extension EmphasizedTextThemeX on BuildContext {
  EmphasizedTextTheme get emphasizedText =>
      Theme.of(this).extension<EmphasizedTextTheme>()!;
}
