import 'package:flutter/widgets.dart';

import 'spring_scheme.dart';

/// Provides the active [ExpressiveSpringScheme] to a subtree — the
/// framework-agnostic way to make the motion scheme swappable without pulling
/// in a state-management dependency.
///
/// Defaults to [ExpressiveSpringScheme.expressive] (M3's recommended scheme).
/// Wrap a subtree to drop to the calmer scheme (M3 adoption level L3):
///
/// ```dart
/// MotionSchemeScope(
///   scheme: ExpressiveSpringScheme.standard,
///   child: ...,
/// )
/// ```
///
/// Read it with `MotionSchemeScope.of(context)`.
class MotionSchemeScope extends InheritedWidget {
  const MotionSchemeScope({
    required this.scheme,
    required super.child,
    super.key,
  });

  /// The scheme exposed to descendants.
  final ExpressiveSpringScheme scheme;

  /// The nearest scheme, or [ExpressiveSpringScheme.expressive] when there is
  /// no [MotionSchemeScope] ancestor.
  static ExpressiveSpringScheme of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<MotionSchemeScope>();
    return scope?.scheme ?? ExpressiveSpringScheme.expressive;
  }

  @override
  bool updateShouldNotify(MotionSchemeScope oldWidget) =>
      scheme != oldWidget.scheme;
}
