import 'package:flutter/material.dart';

import 'expressive_motion.dart';

/// A top-level destination switch — an M3 **fade-through**: when the active
/// [index] changes, the incoming content fades in while scaling up a hair, with
/// no lateral slide (M3 reserves shared-axis slides for forward/backward
/// hierarchy, and fade-through for switching between unrelated top-level
/// destinations).
///
/// Animates the single live child in place — no `AnimatedSwitcher`, so an
/// `IndexedStack` shell is never mounted twice. Honours reduced-motion by
/// rendering the child untouched.
class TabSwitchTransition extends StatefulWidget {
  const TabSwitchTransition({
    required this.index,
    required this.child,
    super.key,
  });

  /// The index of the currently visible destination. Change it to trigger the
  /// fade-through of the new [child].
  final int index;
  final Widget child;

  @override
  State<TabSwitchTransition> createState() => _TabSwitchTransitionState();
}

class _TabSwitchTransitionState extends State<TabSwitchTransition>
    with SingleTickerProviderStateMixin {
  // Created eagerly in initState (NOT a lazy `late final` initializer) so
  // dispose() always has a real controller — under reduced-motion the build
  // path returns the child and never touches it, and a lazy init inside
  // dispose() would look up an inherited widget on a defunct element (unsafe).
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Starts settled (value 1) so the first frame doesn't animate in.
    _controller = AnimationController(
      vsync: this,
      duration: ExpressiveMotion.entrance,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(TabSwitchTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = ExpressiveMotion.enter.transform(_controller.value);
        // Fade-through: fade in + a subtle scale-up, no lateral movement.
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.92 + 0.08 * t, child: child),
        );
      },
      child: widget.child,
    );
  }
}
