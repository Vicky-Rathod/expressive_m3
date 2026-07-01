import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/text_theme.dart';

/// A circular completion gauge with the count in the middle (e.g. `10/13`) — an
/// expressive progress motif. At rest it's a **smooth ring**; when progress
/// *increases* it plays a one-shot **wavy burst** — the arc sweeps up from zero
/// to the current value rippling, then the wave decays back to a smooth circle
/// — so the motion rewards each step instead of rippling forever. Under
/// reduced-motion it's a plain ring arc with no burst.
///
/// A faint remaining-ring shows **only while incomplete** — at 100% the active
/// ring is already the full circle, so a track behind it would just read as a
/// grey halo. The wavy arc + centre count carry the state.
///
/// Set [animationId] for a gauge that lives inside a scroll list, so the intro
/// sweep plays on first appearance / value increase but not on every scroll
/// re-mount.
class CircularWavyProgress extends StatefulWidget {
  const CircularWavyProgress({
    required this.value,
    this.label,
    this.size = 72,
    this.thickness = 4,
    this.color,
    this.trackColor,
    this.labelColor,
    this.animate = true,
    this.animationId,
    super.key,
  });

  /// 0–1 completion fraction (clamped).
  final double value;

  /// Centre text, e.g. `'10/13'`. Null hides the label.
  final String? label;

  /// Diameter in logical pixels.
  final double size;

  /// Ring stroke thickness.
  final double thickness;

  /// Active ring colour. Defaults to `colorScheme.primary`.
  final Color? color;

  /// Remaining-ring colour. Defaults to a faint tint of [color]; only drawn
  /// while incomplete (never as a halo behind a finished ring).
  final Color? trackColor;

  /// Centre label colour. Defaults to [color].
  final Color? labelColor;

  /// When false the gauge is a plain smooth ring at [value] with no wavy burst
  /// — for places where the ripple would repeat too often.
  final bool animate;

  /// Stable identity for this gauge across re-mounts. When set, the intro
  /// "sweep from zero" burst plays only on the gauge's **first** appearance
  /// this app session — or when it comes back with a higher [value] than it
  /// last showed — so a gauge that scrolls out of a list and back does *not*
  /// replay the sweep on every re-entry. Leave null for the legacy behaviour
  /// (sweep on every mount), fine for gauges that never live in a scroll list.
  final String? animationId;

  /// Peak crest height (radial) at 0%. Eases to 0 as it fills. Kept small so
  /// the ripple reads as a gentle wave, not a spiky ring.
  static const double _maxAmplitude = 2;

  /// Sine periods around a full circle.
  static const double _wavesPerTurn = 10;

  @override
  State<CircularWavyProgress> createState() => _CircularWavyProgressState();
}

/// Session-scoped memory of the value each *identified* gauge
/// ([CircularWavyProgress.animationId]) last displayed. Lets a gauge that
/// scrolls out of a list and back tell a genuine first appearance / value bump
/// (→ play the sweep) apart from a mere scroll re-mount (→ stay settled).
/// Resets on app (re)start, so the sweep plays again the "first time opened".
final Map<String, double> _seenWavyValues = <String, double>{};

/// Upper bound on [_seenWavyValues] so a long session that touches many gauges
/// can't grow it without limit — only currently-visible gauges need their
/// last-shown value. Evicting a long-buried entry past the cap is harmless (at
/// worst that gauge sweeps once more if it is ever revisited).
const int _seenWavyValuesCap = 64;

/// Records [value] as [id]'s last-shown value, refreshing its recency and
/// evicting the least-recently-updated entry once the cap is exceeded (Dart's
/// map keeps insertion/update order, so `keys.first` is the oldest).
void _recordWavySeen(String id, double value) {
  _seenWavyValues
    ..remove(id)
    ..[id] = value;
  if (_seenWavyValues.length > _seenWavyValuesCap) {
    _seenWavyValues.remove(_seenWavyValues.keys.first);
  }
}

class _CircularWavyProgressState extends State<CircularWavyProgress>
    with SingleTickerProviderStateMixin {
  // Transient wave "burst": plays once when progress *increases*, then the ring
  // settles to a smooth circle. Starts settled (value 1) so a freshly mounted
  // or unchanged gauge is a calm, plain ring — no perpetual ripple.
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
    value: 1,
  );
  bool _bootstrapped = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs once per State (guarded). Decides whether *this* appearance of the
    // gauge should play the "sweep from zero" burst, or start already settled.
    if (_bootstrapped) return;
    _bootstrapped = true;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final id = widget.animationId;
    if (!widget.animate || reduceMotion) {
      _burst.value = 1; // plain smooth ring, no sweep
      // Deliberately not recorded: a gauge that only ever rendered under
      // reduced-motion was never actually swept, so it should still count as a
      // genuine first appearance (and sweep once) if motion is later enabled.
      return;
    }
    if (id == null) {
      // No identity → legacy behaviour: sweep on every mount.
      if (widget.value > 0) _burst.forward(from: 0);
      return;
    }
    // Identity given: burst only on the genuine first appearance this session,
    // or when the gauge returns with a higher value than it last showed. A
    // scroll re-mount (already seen, same-or-lower value) settles silently —
    // this is what stops the sweep replaying every time it scrolls back in.
    final seen = _seenWavyValues[id];
    final grew = seen != null && widget.value > seen;
    if ((seen == null || grew) && widget.value > 0) {
      _burst.forward(from: 0);
    } else {
      _burst.value = 1;
    }
    _recordWavySeen(id, widget.value);
  }

  @override
  void didUpdateWidget(CircularWavyProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final id = widget.animationId;
    final canAnimate = widget.animate && !reduceMotion;
    if (canAnimate && id != null && id != oldWidget.animationId) {
      // The gauge slot was reused for a *different* logical gauge without a
      // fresh State (no ValueKey). Decide from the new id's own history, not
      // the previous widget's value: sweep if unseen or returning higher.
      final seen = _seenWavyValues[id];
      final grew = seen != null && widget.value > seen;
      if ((seen == null || grew) && widget.value > 0) {
        _burst.forward(from: 0);
      } else {
        _burst.value = 1;
      }
    } else if (canAnimate && widget.value > oldWidget.value) {
      // Same identity, value increased in place → the "values updated" burst.
      _burst.forward(from: 0);
    }
    if (id != null) _recordWavySeen(id, widget.value);
  }

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final target = widget.value.clamp(0.0, 1.0);
    final color = widget.color ?? scheme.primary;
    final track = widget.trackColor ?? color.withValues(alpha: 0.18);
    final labelColor = widget.labelColor ?? color;

    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _burst,
        builder: (context, _) {
          // A burst sweeps the arc up from ZERO to [target] while rippling
          // (phase 1), then holds at target while the wave calms to a smooth
          // ring (phase 2). At rest (_burst == 1) it's a plain smooth ring.
          final t = _burst.value;
          const sweepEnd = 0.55;
          final double displayFraction;
          final double waveStrength;
          if (t < sweepEnd) {
            displayFraction =
                target * Curves.easeOutCubic.transform(t / sweepEnd);
            waveStrength = 1;
          } else {
            displayFraction = target;
            waveStrength = 1 - (t - sweepEnd) / (1 - sweepEnd);
          }
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: Size.square(widget.size),
                painter: _CircularWavyPainter(
                  fraction: displayFraction,
                  amplitude: CircularWavyProgress._maxAmplitude * waveStrength,
                  phase: t * 2,
                  thickness: widget.thickness,
                  color: color,
                  track: track,
                ),
              ),
              if (widget.label != null)
                Text(
                  widget.label!,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(color: labelColor, fontWeight: FontWeight.w800)
                      .numericId,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CircularWavyPainter extends CustomPainter {
  _CircularWavyPainter({
    required this.fraction,
    required this.amplitude,
    required this.phase,
    required this.thickness,
    required this.color,
    required this.track,
  });

  final double fraction;
  final double amplitude;
  final double phase;
  final double thickness;
  final Color color;
  final Color? track;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    // Keep the crest (radius + maxAmp) inside the box.
    final radius = (size.shortestSide - thickness) / 2 -
        CircularWavyProgress._maxAmplitude;
    if (radius <= 0) return;

    const start = -math.pi / 2; // 12 o'clock
    final sweep = fraction.clamp(0.0, 1.0) * 2 * math.pi;
    // M3-Expressive: the track is only the *remaining* arc, separated from the
    // active arc by a small gap on each side — never a full ring sitting behind
    // the wave.
    final gap = (thickness + 3) / radius;

    final trackColor = track;
    if (trackColor != null && fraction < 1) {
      final trackStart = start + sweep + gap;
      final trackSweep = (2 * math.pi - sweep) - 2 * gap;
      if (trackSweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: radius),
          trackStart,
          trackSweep,
          false,
          Paint()
            ..color = trackColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = thickness
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
      }
    }

    if (fraction <= 0) return;
    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final path = Path();
    // ~1.5° resolution so the wave is smooth.
    final steps = math.max(2, (sweep / (math.pi / 120)).round());
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = start + sweep * t;
      final r = amplitude <= 0.1
          ? radius
          : radius +
              amplitude *
                  math.sin(
                    CircularWavyProgress._wavesPerTurn * sweep * t +
                        phase * 2 * math.pi,
                  );
      final point = Offset(
        centre.dx + r * math.cos(angle),
        centre.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path, active);
  }

  @override
  bool shouldRepaint(_CircularWavyPainter old) =>
      old.fraction != fraction ||
      old.amplitude != amplitude ||
      old.phase != phase ||
      old.thickness != thickness ||
      old.color != color ||
      old.track != track;
}
