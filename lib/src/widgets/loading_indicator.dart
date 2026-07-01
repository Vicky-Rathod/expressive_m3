import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/expressive_motion.dart';
import '../shapes/expressive_shapes.dart';

/// Material 3 Expressive **loading indicator** — a shape-morphing spinner for
/// indeterminate waits (the M3E replacement for a plain circular spinner). It
/// morphs through the seven M3 indicator shapes while rotating, using the
/// `material_new_shapes` morph engine via [ShapeClip].
///
/// Matches the M3 spec (androidx `LoadingIndicator.kt`): the indeterminate
/// shape sequence, a ~650ms morph per shape, a decoupled ~4.6s rotation with a
/// quarter-turn per morph, and the 38dp-glyph / 48dp-container sizing.
///
/// * [contained] renders the glyph on a `primaryContainer` disc with an
///   `onPrimaryContainer` glyph (M3 "contained" variant).
/// * Honours reduced-motion by showing a single static shape (no morph/spin).
class ExpressiveLoadingIndicator extends StatefulWidget {
  const ExpressiveLoadingIndicator({
    this.size = 48,
    this.color,
    this.contained = false,
    super.key,
  });

  /// Outer square dimension (the tonal disc when [contained]).
  final double size;

  /// Fill colour of the morphing glyph (uncontained). Defaults to
  /// `colorScheme.primary`. Ignored when [contained] (uses onPrimaryContainer).
  final Color? color;

  /// Sit the glyph on a `primaryContainer` disc (M3 contained variant).
  final bool contained;

  @override
  State<ExpressiveLoadingIndicator> createState() =>
      _ExpressiveLoadingIndicatorState();
}

class _ExpressiveLoadingIndicatorState extends State<ExpressiveLoadingIndicator>
    with TickerProviderStateMixin {
  // M3 indeterminate morph sequence (LoadingIndicator.kt
  // IndeterminateIndicatorPolygons), in order, looping.
  static const List<ExpressiveShape> _shapes = <ExpressiveShape>[
    ExpressiveShape.softBurst,
    ExpressiveShape.cookie9Sided,
    ExpressiveShape.pentagon,
    ExpressiveShape.pill,
    ExpressiveShape.sunny,
    ExpressiveShape.cookie4Sided,
    ExpressiveShape.oval,
  ];

  // M3: one shape morph per ~650ms; a decoupled ~4.6s global rotation.
  static const Duration _morphDuration = Duration(milliseconds: 650);
  static const Duration _spinDuration = Duration(milliseconds: 4666);
  // 38dp active glyph inside a 48dp container.
  static const double _glyphScale = 38 / 48;

  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: _morphDuration,
  )..addStatusListener(_onMorphDone);
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: _spinDuration,
  );
  int _index = 0;
  bool _started = false;

  void _onMorphDone(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() => _index = (_index + 1) % _shapes.length);
      _morph.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _morph.stop();
      _spin.stop();
      return;
    }
    if (!_started) {
      _started = true;
      _morph.forward();
      _spin.repeat();
    } else {
      if (!_spin.isAnimating) _spin.repeat();
      if (!_morph.isAnimating && _morph.status != AnimationStatus.completed) {
        _morph.forward(from: _morph.value);
      }
    }
  }

  @override
  void dispose() {
    _morph.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final glyphColor = widget.contained
        ? scheme.onPrimaryContainer
        : (widget.color ?? scheme.primary);
    final glyphSize =
        widget.contained ? widget.size * _glyphScale : widget.size;

    final Widget glyph;
    if (reduce) {
      glyph = SizedBox.square(
        dimension: glyphSize,
        child: ShapeClip(
          shape: ExpressiveShape.softBurst,
          child: ColoredBox(color: glyphColor),
        ),
      );
    } else {
      glyph = AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[_morph, _spin]),
        builder: (context, _) {
          final t = ExpressiveMotion.emphasized.transform(_morph.value);
          // Continuous spin + a quarter-turn advanced across each morph.
          final angle = _spin.value * 2 * math.pi + t * (math.pi / 2);
          return Transform.rotate(
            angle: angle,
            child: SizedBox.square(
              dimension: glyphSize,
              child: ShapeClip(
                from: _shapes[_index],
                shape: _shapes[(_index + 1) % _shapes.length],
                t: t,
                child: ColoredBox(color: glyphColor),
              ),
            ),
          );
        },
      );
    }

    if (!widget.contained) return Center(child: glyph);
    return Center(
      child: Container(
        width: widget.size,
        height: widget.size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: glyph,
      ),
    );
  }
}
