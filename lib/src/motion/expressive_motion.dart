import 'package:flutter/material.dart';

/// Centralised **transition** motion tokens (easing curves + durations) for
/// Material 3 motion.
///
/// M3 runs two motion systems and this class is the *transitions* half
/// (curves + durations, for screen/element entrances and exits). The
/// *motion-physics* half — springs for component/state interaction — lives in
/// [ExpressiveSpringScheme] (`spring_scheme.dart`).
///
/// Expressive but **disciplined**: motion settles, it does not oscillate.
/// Animation signals state and rewards the key action, it never bounces for
/// show. Widgets read these tokens instead of inlining their own
/// durations/curves so an app shares one motion language and a single tuning
/// point.
class ExpressiveMotion {
  const ExpressiveMotion._();

  // ── Durations ─────────────────────────────────────────────────────────
  // Tuned values inside the M3 duration band; the matching M3 `Durations.*`
  // token is noted for traceability.

  /// One-shot entrances (list items, screen sections, a hero card).
  /// ≈ M3 `Durations.medium3` (350ms).
  static const Duration entrance = Duration(milliseconds: 360);

  /// In-place state changes (chip selection, card status, expand/collapse).
  /// ≈ M3 `Durations.medium1` (250ms).
  static const Duration settle = Duration(milliseconds: 240);

  /// Press / tap feedback. ≈ M3 `Durations.short3` (150ms).
  static const Duration press = Duration(milliseconds: 140);

  /// Route enter (a screen arriving). M3 pair: Emphasized-decelerate @ 400ms.
  static const Duration routeEnter = Durations.medium4; // 400ms

  /// Route exit (a screen leaving). M3 pair: Emphasized-accelerate @ 200ms.
  static const Duration routeExit = Durations.short4; // 200ms

  // ── Easing curves (M3 framework tokens — no hand-typed béziers) ─────────

  /// Entrances rise-and-fade in on this. M3 **emphasized-decelerate** — the
  /// curve for an element *entering* the screen.
  static const Curve enter = Easing.emphasizedDecelerate;

  /// Exits. M3 **emphasized-accelerate** — the curve for an element *leaving*.
  static const Curve exit = Easing.emphasizedAccelerate;

  /// M3 **emphasized-decelerate** (alias of [enter]) — explicit name for
  /// transitions that bring something onto the screen.
  static const Curve emphasizedDecelerate = Easing.emphasizedDecelerate;

  /// M3 **emphasized-accelerate** (alias of [exit]).
  static const Curve emphasizedAccelerate = Easing.emphasizedAccelerate;

  /// M3 **standard** easing — utilitarian, begins-and-ends-on-screen.
  static const Curve standard = Easing.standard;

  /// The genuine M3 **emphasized** curve — a two-segment `ThreePointCubic`
  /// (accelerate → decelerate), for the boldest single begin-and-end-on-screen
  /// moment (in-place state morphs: selection, expand). NOT a single `Cubic`;
  /// that trap maps to standard.
  static const Curve emphasized = Curves.easeInOutCubicEmphasized;

  // ── Reduced-motion gate ─────────────────────────────────────────────────

  /// Returns [duration], or [Duration.zero] when the platform/user has
  /// asked for reduced motion — call sites then snap straight to the end
  /// state. Always gate animated widgets through this.
  static Duration durationOf(BuildContext context, Duration duration) =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
          ? Duration.zero
          : duration;
}
