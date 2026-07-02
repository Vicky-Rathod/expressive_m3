import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../haptics.dart';
import '../motion/expressive_motion.dart';
import 'loading_indicator.dart';

/// A fully custom **pull-to-refresh** that owns the drag gesture itself, so the
/// M3-Expressive **shape-morphing loading indicator** is revealed *progressively
/// as you pull* — it fades and grows with the drag, snaps to an armed state past
/// the [triggerDistance] (with a haptic), holds while [onRefresh] runs, then
/// settles back.
///
/// Unlike wrapping the framework's `RefreshIndicator`, the indicator here tracks
/// the finger the whole way down rather than only appearing once armed. Built on
/// [ScrollNotification]s (overscroll), so it works with any scrollable child and
/// doesn't shift the content — the indicator floats over the top edge.
///
/// Honours reduced-motion: the settle/return animations collapse to instant and
/// the indicator itself renders a static shape.
class ExpressiveRefreshIndicator extends StatefulWidget {
  const ExpressiveRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    this.displacement = 40,
    this.triggerDistance = 120,
    this.color,
    super.key,
  });

  /// Called when the user pulls past [triggerDistance] and releases; its future
  /// keeps the indicator up until it completes.
  final Future<void> Function() onRefresh;

  /// The scrollable this refresh gesture drives.
  final Widget child;

  /// Distance from the top where the indicator starts — set this to the height
  /// of any pinned header (e.g. an app's filter strip) so it clears it inside a
  /// [NestedScrollView].
  final double edgeOffset;

  /// How far below [edgeOffset] the indicator settles while refreshing.
  final double displacement;

  /// Pull distance (logical px) needed to arm a refresh.
  final double triggerDistance;

  /// Overrides the indicator disc colour; defaults to `primaryContainer`.
  final Color? color;

  @override
  State<ExpressiveRefreshIndicator> createState() =>
      _ExpressiveRefreshIndicatorState();
}

class _ExpressiveRefreshIndicatorState extends State<ExpressiveRefreshIndicator>
    with SingleTickerProviderStateMixin {
  // Unbounded so an over-pull can exceed 1.0; visuals clamp. 1.0 == armed.
  late final AnimationController _pull = AnimationController.unbounded(
    vsync: this,
    value: 0,
  );

  bool _dragging = false;
  bool _refreshing = false;
  bool _armed = false;

  Duration _dur(Duration d) => ExpressiveMotion.durationOf(context, d);

  bool _onNotification(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (_refreshing) return false;

    if (n is ScrollStartNotification) {
      // Engage whenever a scroll starts at the top edge — inside a
      // NestedScrollView the drag is coordinated, so we can't rely on
      // `dragDetails` being present (it is often null on the inner body).
      if (n.metrics.extentBefore == 0) {
        _dragging = true;
        _armed = false;
        _pull.value = 0;
      }
    } else if (n is ScrollUpdateNotification && _dragging) {
      // Scrolled back into real content → abandon the pull. Otherwise (bouncing
      // physics) the pull-down arrives as a negative scrollDelta.
      if (n.metrics.extentBefore > 0) {
        _cancel();
      } else {
        final delta = n.scrollDelta;
        if (delta != null) {
          _pull.value = math.max(
            0,
            _pull.value - delta / widget.triggerDistance,
          );
          _updateArmed();
        }
      }
    } else if (n is OverscrollNotification && _dragging) {
      // Clamping physics report the pull-down as a negative overscroll (with
      // no dragDetails inside a NestedScrollView).
      _pull.value = math.max(
        0,
        _pull.value - n.overscroll / widget.triggerDistance,
      );
      _updateArmed();
    } else if (n is ScrollEndNotification && _dragging) {
      _dragging = false;
      if (_pull.value >= 1.0) {
        _startRefresh();
      } else {
        _cancel();
      }
    }
    return false;
  }

  void _updateArmed() {
    final armed = _pull.value >= 1.0;
    if (armed && !_armed) {
      _armed = true;
      ExpressiveHaptics.selection();
    } else if (!armed && _armed) {
      _armed = false;
    }
  }

  void _startRefresh() {
    _refreshing = true;
    _pull.animateTo(
      1,
      duration: _dur(ExpressiveMotion.routeExit),
      curve: ExpressiveMotion.emphasized,
    );
    widget.onRefresh().whenComplete(() {
      if (!mounted) return;
      _refreshing = false;
      _armed = false;
      _pull.animateTo(
        0,
        duration: _dur(ExpressiveMotion.entrance),
        curve: ExpressiveMotion.emphasized,
      );
    });
  }

  void _cancel() {
    _dragging = false;
    _armed = false;
    _pull.animateTo(
      0,
      duration: _dur(ExpressiveMotion.settle),
      curve: ExpressiveMotion.standard,
    );
  }

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onNotification,
      child: Stack(
        children: <Widget>[
          widget.child,
          Positioned(
            top: widget.edgeOffset,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedBuilder(
                  animation: _pull,
                  builder: (context, child) {
                    final raw = _pull.value;
                    if (raw <= 0) return const SizedBox.shrink();
                    final v = raw.clamp(0.0, 1.0);
                    return Transform.translate(
                      offset: Offset(0, v * widget.displacement),
                      child: Opacity(
                        opacity: v,
                        child:
                            Transform.scale(scale: 0.6 + 0.4 * v, child: child),
                      ),
                    );
                  },
                  child: _IndicatorDisc(color: widget.color),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IndicatorDisc extends StatelessWidget {
  const _IndicatorDisc({this.color});

  static const double _size = 48;

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: color ?? scheme.primaryContainer,
      elevation: 3,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: const SizedBox.square(
        dimension: _size,
        child: ExpressiveLoadingIndicator(size: _size, contained: true),
      ),
    );
  }
}
