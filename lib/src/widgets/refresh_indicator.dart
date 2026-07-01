import 'package:flutter/material.dart';

import '../motion/expressive_motion.dart';
import 'loading_indicator.dart';

/// Pull-to-refresh that shows the M3-Expressive **shape-morphing loading
/// indicator** instead of the stock circular [RefreshProgressIndicator].
///
/// Wraps [RefreshIndicator.noSpinner] — which owns the drag gesture, the arm
/// threshold and the [onRefresh] future but paints nothing itself — and floats
/// a contained [ExpressiveLoadingIndicator] near the top edge while the refresh
/// is snapping / running. Like Material's own spinner the list does not shift;
/// the indicator hovers over the top and fades away (emphasized easing) when
/// done.
///
/// Drop-in for a [RefreshIndicator] around any scrollable child.
class ExpressiveRefreshIndicator extends StatefulWidget {
  const ExpressiveRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    super.key,
  });

  /// Called when the user pulls far enough to arm a refresh; its future keeps
  /// the indicator up until it completes.
  final Future<void> Function() onRefresh;

  /// Distance from the top edge where the indicator settles — set this to the
  /// height of any pinned header so the indicator clears it inside a
  /// [NestedScrollView]. Mirrors [RefreshIndicator.edgeOffset].
  final double edgeOffset;

  /// The scrollable this refresh gesture drives.
  final Widget child;

  @override
  State<ExpressiveRefreshIndicator> createState() =>
      _ExpressiveRefreshIndicatorState();
}

class _ExpressiveRefreshIndicatorState
    extends State<ExpressiveRefreshIndicator> {
  // 48dp contained disc (the M3 loading-indicator container size), floated a
  // small gap below [edgeOffset].
  static const double _discSize = 48;
  static const double _gap = 8;

  RefreshIndicatorStatus? _status;

  // Shown only once a refresh is committed (release → settle → run), so a
  // half-pull the user backs out of never flashes the indicator.
  bool get _showing =>
      _status == RefreshIndicatorStatus.snap ||
      _status == RefreshIndicatorStatus.refresh;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final duration = ExpressiveMotion.durationOf(
      context,
      ExpressiveMotion.entrance,
    );
    return RefreshIndicator.noSpinner(
      onRefresh: widget.onRefresh,
      onStatusChange: (status) {
        if (mounted) setState(() => _status = status);
      },
      child: Stack(
        children: <Widget>[
          widget.child,
          Positioned(
            top: widget.edgeOffset + _gap,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedSlide(
                  // Tucks up out of sight above its settle point when idle.
                  offset: _showing ? Offset.zero : const Offset(0, -1),
                  duration: duration,
                  curve: ExpressiveMotion.emphasized,
                  child: AnimatedOpacity(
                    opacity: _showing ? 1 : 0,
                    duration: duration,
                    curve: ExpressiveMotion.emphasized,
                    child: Material(
                      color: scheme.primaryContainer,
                      elevation: 3,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: const SizedBox.square(
                        dimension: _discSize,
                        child: ExpressiveLoadingIndicator(
                          size: _discSize,
                          contained: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
