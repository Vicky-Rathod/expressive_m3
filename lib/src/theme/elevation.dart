import 'package:flutter/material.dart';

/// Material 3 elevation — expressed as **tone**, not shadow.
///
/// M3 (and M3 Expressive) reads depth primarily through *surface-container*
/// tones rather than drop shadows: a higher element sits on a higher tonal
/// surface. This token maps the six M3 elevation levels (`md.sys.elevation.*`,
/// the 0/1/3/6/8/12 dp ladder) to the `ColorScheme` surface-container role that
/// carries that depth, so components pick a *tone* by level instead of a raw
/// shadow.
///
/// Usage: `color: ExpressiveElevation.surface(scheme, ExpressiveElevation.level2)`
/// and keep `elevation: 0` + a transparent `surfaceTintColor` (the flat M3E
/// look). Reach for a real shadow only for transient overlays (menus, dragged
/// items) where M3 still uses one.
class ExpressiveElevation {
  const ExpressiveElevation._();

  /// The M3 elevation dp ladder (used where a numeric `elevation:` is needed,
  /// e.g. transient overlays). Most surfaces stay at [level0] and lean on tone.
  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
  static const double level4 = 8;
  static const double level5 = 12;

  /// The surface-container tone for a given elevation level — the M3 tonal
  /// elevation mapping:
  ///   • level0 → `surface`
  ///   • level1 → `surfaceContainerLow`
  ///   • level2 → `surfaceContainer`
  ///   • level3 → `surfaceContainerHigh`
  ///   • level4/5 → `surfaceContainerHighest`
  static Color surface(ColorScheme scheme, double level) {
    if (level <= level0) return scheme.surface;
    if (level <= level1) return scheme.surfaceContainerLow;
    if (level <= level2) return scheme.surfaceContainer;
    if (level <= level3) return scheme.surfaceContainerHigh;
    return scheme.surfaceContainerHighest;
  }
}
