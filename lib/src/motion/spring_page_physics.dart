import 'package:flutter/material.dart';

import 'spring_scheme.dart';

/// Page-snapping scroll physics that settles on a spring instead of the stock
/// friction curve — the feel a paged `TabBarView` gets when you fling between
/// pages. Mirrors the framework's [PageScrollPhysics] page-rounding, but
/// releases into a [ScrollSpringSimulation] built from the M3
/// [ExpressiveSpringScheme] expressive spatial-default spring (a partial-screen
/// spatial motion — a touch of life that still settles cleanly).
class SpringPagePhysics extends ScrollPhysics {
  const SpringPagePhysics({super.parent});

  @override
  SpringPagePhysics applyTo(ScrollPhysics? ancestor) =>
      SpringPagePhysics(parent: buildParent(ancestor));

  double _page(ScrollMetrics position) =>
      position.pixels / position.viewportDimension;

  double _pixels(ScrollMetrics position, double page) =>
      page * position.viewportDimension;

  double _target(ScrollMetrics position, Tolerance tolerance, double velocity) {
    var page = _page(position);
    if (velocity < -tolerance.velocity) {
      page -= 0.5;
    } else if (velocity > tolerance.velocity) {
      page += 0.5;
    }
    return _pixels(position, page.roundToDouble());
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    // Let the parent handle over-scroll at the ends.
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final target = _target(position, tolerance, velocity);
    if (target == position.pixels) return null;
    return ScrollSpringSimulation(
      ExpressiveSpringScheme.expressive.spatialDefault,
      position.pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }

  // Page physics shouldn't let assistive tech implicitly scroll a half page.
  @override
  bool get allowImplicitScrolling => false;
}
