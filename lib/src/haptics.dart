import 'dart:async';

import 'package:flutter/services.dart';

/// A centralised, deliberately subtle haptic vocabulary. Routing every buzz
/// through here keeps the feedback consistent and tunable in one place.
///
/// Calls are fire-and-forget: the platform-channel future is intentionally
/// discarded (a dropped haptic is never worth awaiting), so call sites stay
/// synchronous.
class ExpressiveHaptics {
  const ExpressiveHaptics._();

  /// Light tick for discrete selections — pressing a control, switching a tab,
  /// flipping a toggle. The lightest feedback the platform offers.
  static void selection() => unawaited(HapticFeedback.selectionClick());

  /// Soft confirmation that a press has landed on an actionable surface.
  static void light() => unawaited(HapticFeedback.lightImpact());

  /// A positive outcome the user should feel — a save, submit or activation
  /// succeeding.
  static void success() => unawaited(HapticFeedback.mediumImpact());

  /// A blocked or invalid action the user should notice — a failed submit, a
  /// gate refusing, a validation error.
  static void warning() => unawaited(HapticFeedback.heavyImpact());
}
