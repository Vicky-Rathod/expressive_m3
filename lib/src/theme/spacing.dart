import 'package:flutter/widgets.dart';

/// Spacing scale — the 8dp Material 3 grid. Widgets read from here rather than
/// inlining raw numeric literals.
///
/// The t-shirt names map onto M3's `md.sys.measurement.space*` ladder
/// (`spaceN = (N/100) × 8dp`, baseline `space100 = 8`):
///
/// | Token  | dp | M3 token |
/// |--------|----|----------|
/// | `xxs`  | 2  | space25  |
/// | `xs`   | 4  | space50  |
/// | `sm`   | 8  | space100 (baseline) |
/// | `md`   | 12 | space150 |
/// | `lg`   | 16 | space200 |
/// | `xl`   | 24 | space300 |
/// | `xxl`  | 32 | space400 |
/// | `xxxl` | 48 | space600 |
///
/// M3 spacing categories: **padding** (inside an element), **gap** (between
/// elements), **margin** (outside; reach for it last). Use
/// [insetAll]/[insetSymmetric]/[insetOnly] (directional) over
/// `EdgeInsets.only(left/right)` so leading/trailing swap correctly in RTL.
class ExpressiveSpacing {
  const ExpressiveSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Minimum tap target (Material accessibility guidance).
  static const double minTapTarget = 48;
}

/// Directional-by-default padding (start/end swap in RTL). Prefer these over
/// `EdgeInsets.all/symmetric/only` so leading/trailing lay out correctly in
/// RTL — M3 spacing position semantics treat leading/trailing as directional.
EdgeInsetsDirectional insetAll(double value) =>
    EdgeInsetsDirectional.all(value);

EdgeInsetsDirectional insetSymmetric({
  double horizontal = 0,
  double vertical = 0,
}) =>
    EdgeInsetsDirectional.symmetric(
      horizontal: horizontal,
      vertical: vertical,
    );

EdgeInsetsDirectional insetOnly({
  double start = 0,
  double top = 0,
  double end = 0,
  double bottom = 0,
}) =>
    EdgeInsetsDirectional.only(
      start: start,
      top: top,
      end: end,
      bottom: bottom,
    );
