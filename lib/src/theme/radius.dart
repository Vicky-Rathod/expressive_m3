/// Corner-radius tokens — the full Material 3 (Expressive) corner scale.
///
/// The t-shirt names map onto M3's `md.sys.shape.corner.*` ladder; the dp
/// values are exactly the M3 / Compose `ShapeTokens` scale:
///
/// | Token            | dp | M3 corner token             |
/// |------------------|----|-----------------------------|
/// | (BorderRadius.zero) | 0  | None                     |
/// | `sm`             | 4  | Extra-small                 |
/// | `md`             | 8  | Small                       |
/// | `lg`             | 12 | Medium                      |
/// | `xl`             | 16 | Large                       |
/// | `largeIncreased` | 20 | Large increased (M3E)       |
/// | `xxl`            | 28 | Extra-large                 |
/// | `xlIncreased`    | 32 | Extra-large increased (M3E) |
/// | `xxxl`           | 48 | Extra-extra-large (M3E)     |
/// | `pill`           | ∞  | Full (stadium)              |
///
/// Note the names are offset from M3's (`sm` = M3 *extra-small*); the dp value
/// is what matters. `xxl` is **28** (M3 Extra-large), NOT 48 — use [xxxl] for
/// the 48dp extra-extra-large surface.
class ExpressiveRadius {
  const ExpressiveRadius._();

  static const double none = 0;
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;

  /// M3E "large increased" — 20dp.
  static const double largeIncreased = 20;

  /// Extra-large container corner — M3's expressive large-surface radius
  /// (selectable cards, hero sheets). M3 token: Extra-large (28dp).
  static const double xxl = 28;

  /// M3E "extra-large increased" — 32dp.
  static const double xlIncreased = 32;

  /// M3E "extra-extra-large" — 48dp. The biggest rounded surface short of a
  /// stadium ([pill]); use for full-bleed hero containers.
  static const double xxxl = 48;

  static const double pill = 999;
}
