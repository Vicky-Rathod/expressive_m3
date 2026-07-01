import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// The Material 3 Expressive **motion-physics scheme** — the spring matrix M3
/// defines: two families × three speeds, as Flutter-native
/// [SpringDescription]s (driven via [SpringDrive.springTo] /
/// `AnimationController.animateWith` — no third-party motion builder).
///
/// * **spatial** springs animate position / size / shape / corners and are
///   under-damped (ratio < 1 → a touch of overshoot / bounce).
/// * **effects** springs animate colour / opacity and are critically damped
///   (ratio = 1 → no overshoot).
/// * **speeds**: `fast` for small components (press, switches, chips),
///   `default` for partial-screen elements (sheets, cards), `slow` for
///   full-screen motion.
///
/// Two presets: [expressive] (M3's recommended default — engaging, spatial
/// springs bounce) and [standard] (utilitarian, calmer). The stiffness +
/// damping-ratio numbers are the Compose `ExpressiveMotionTokens` /
/// `StandardMotionTokens` (v0_14_0) fed straight into
/// `SpringDescription.withDampingRatio(mass: 1, …)` — no lossy conversion.
///
/// Pure (Flutter physics only). Provide the active scheme to a subtree with
/// `MotionSchemeScope` and override it per screen (M3 adoption level L3).
@immutable
class ExpressiveSpringScheme {
  const ExpressiveSpringScheme({
    required this.spatialDefault,
    required this.spatialFast,
    required this.spatialSlow,
    required this.effectsDefault,
    required this.effectsFast,
    required this.effectsSlow,
  });

  /// Overshoot-allowed springs (position, size, shape, corners).
  final SpringDescription spatialDefault, spatialFast, spatialSlow;

  /// No-overshoot springs (colour, opacity).
  final SpringDescription effectsDefault, effectsFast, effectsSlow;

  static SpringDescription _spring(double stiffness, double ratio) =>
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: stiffness,
        ratio: ratio,
      );

  /// M3's recommended scheme — engaging motion, spatial springs bounce.
  static final ExpressiveSpringScheme expressive = ExpressiveSpringScheme(
    spatialDefault: _spring(380, 0.8),
    spatialFast: _spring(800, 0.6),
    spatialSlow: _spring(200, 0.8),
    effectsDefault: _spring(1600, 1),
    effectsFast: _spring(3800, 1),
    effectsSlow: _spring(800, 1),
  );

  /// Utilitarian scheme — functional, minimal overshoot.
  static final ExpressiveSpringScheme standard = ExpressiveSpringScheme(
    spatialDefault: _spring(700, 0.9),
    spatialFast: _spring(1400, 0.9),
    spatialSlow: _spring(300, 0.9),
    effectsDefault: _spring(1600, 1),
    effectsFast: _spring(3800, 1),
    effectsSlow: _spring(800, 1),
  );
}

/// Drive an [AnimationController] with a spring toward [target], preserving the
/// controller's current value **and velocity** so an interrupted animation
/// retargets smoothly mid-flight — the reason M3 motion physics uses springs
/// over fixed-duration curves. Use an unbounded controller
/// (`AnimationController.unbounded`) for springs that overshoot.
extension SpringDrive on AnimationController {
  TickerFuture springTo(
    double target,
    SpringDescription spec, {
    double? velocity,
  }) =>
      animateWith(
        SpringSimulation(spec, value, target, velocity ?? this.velocity),
      );
}
