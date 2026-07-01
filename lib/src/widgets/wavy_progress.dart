import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Material 3 Expressive **wavy linear progress** — a horizontal bar whose
/// active portion is a sine wave, with a small gap before the straight remaining
/// track and a stop indicator at the far end.
///
/// Pass [value] (0–1) for determinate progress, or leave it null for an
/// indeterminate sweep. The wave animates unless the platform asks for reduced
/// motion, in which case it renders as a flat bar.
class ExpressiveWavyLinearProgress extends StatefulWidget {
  const ExpressiveWavyLinearProgress({
    this.value,
    this.amplitude = 3,
    this.wavelength = 20,
    this.thickness = 4,
    this.color,
    this.trackColor,
    this.showStopIndicator = true,
    super.key,
  });

  /// Completion fraction 0–1, or null for indeterminate.
  final double? value;

  /// Peak wave height in logical pixels.
  final double amplitude;

  /// Distance between wave crests in logical pixels.
  final double wavelength;

  /// Line stroke thickness.
  final double thickness;

  /// Active wave colour. Defaults to `colorScheme.primary`.
  final Color? color;

  /// Remaining-track colour. Defaults to `colorScheme.secondaryContainer`.
  final Color? trackColor;

  /// Draw the stop indicator dot at the far end (M3 determinate).
  final bool showStopIndicator;

  @override
  State<ExpressiveWavyLinearProgress> createState() =>
      _ExpressiveWavyLinearProgressState();
}

class _ExpressiveWavyLinearProgressState
    extends State<ExpressiveWavyLinearProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool get _reduce => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = widget.color ?? scheme.primary;
    final track = widget.trackColor ?? scheme.secondaryContainer;
    final reduce = _reduce;
    final height = math.max(
      widget.thickness + 2 * widget.amplitude,
      widget.thickness + 6,
    );

    return SizedBox(
      height: height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _WavyLinePainter(
            value: widget.value,
            phase: reduce ? 0 : _c.value,
            amplitude: reduce ? 0 : widget.amplitude,
            wavelength: widget.wavelength,
            thickness: widget.thickness,
            color: color,
            track: track,
            showStop: widget.showStopIndicator,
          ),
        ),
      ),
    );
  }
}

class _WavyLinePainter extends CustomPainter {
  _WavyLinePainter({
    required this.value,
    required this.phase,
    required this.amplitude,
    required this.wavelength,
    required this.thickness,
    required this.color,
    required this.track,
    required this.showStop,
  });

  final double? value;
  final double phase;
  final double amplitude;
  final double wavelength;
  final double thickness;
  final Color color;
  final Color track;
  final bool showStop;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;
    final w = size.width;
    final gap = thickness + 4;

    // Resolve the active span [start, end] in pixels.
    double start;
    double end;
    if (value != null) {
      start = 0;
      end = value!.clamp(0.0, 1.0) * w;
    } else if (amplitude == 0) {
      // Reduced-motion indeterminate: a static middle chunk.
      start = w * 0.35;
      end = w * 0.65;
    } else {
      // Indeterminate sweep: a ~35%-wide block travelling left → right.
      const headWidth = 0.35;
      final center = phase * (1 + headWidth);
      start = ((center - headWidth) * w).clamp(0.0, w);
      end = (center * w).clamp(0.0, w);
    }

    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Active wave.
    if (end > start) {
      final path = Path();
      final steps = math.max(2, ((end - start) / 2).round());
      for (var i = 0; i <= steps; i++) {
        final x = start + (end - start) * (i / steps);
        final y = amplitude <= 0
            ? midY
            : midY +
                amplitude *
                    math.sin(
                      (x / wavelength) * 2 * math.pi + phase * 2 * math.pi,
                    );
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, active);
    }

    // Remaining straight track (determinate only), after a small gap.
    if (value != null) {
      final trackStart = math.min(end + gap, w);
      if (trackStart < w) {
        canvas.drawLine(
          Offset(trackStart, midY),
          Offset(w, midY),
          Paint()
            ..color = track
            ..style = PaintingStyle.stroke
            ..strokeWidth = thickness
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
      }
      if (showStop) {
        canvas.drawCircle(
          Offset(w - thickness / 2, midY),
          thickness / 2,
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WavyLinePainter old) =>
      old.value != value ||
      old.phase != phase ||
      old.amplitude != amplitude ||
      old.color != color ||
      old.track != track;
}

/// Material 3 Expressive **wavy circular progress** — a determinate ring whose
/// active arc ripples. A leaner companion to a full progress gauge: no centre
/// label, no burst, just a wavy determinate ring + remaining track.
///
/// The wave animates unless the platform asks for reduced motion, in which case
/// it renders as a smooth ring.
class ExpressiveWavyCircularProgress extends StatefulWidget {
  const ExpressiveWavyCircularProgress({
    required this.value,
    this.size = 48,
    this.thickness = 4,
    this.amplitude = 2,
    this.waves = 10,
    this.color,
    this.trackColor,
    super.key,
  });

  /// Completion fraction 0–1.
  final double value;

  /// Diameter in logical pixels.
  final double size;

  /// Ring stroke thickness.
  final double thickness;

  /// Peak wave height (radial).
  final double amplitude;

  /// Number of wave crests around a full turn.
  final double waves;

  /// Active ring colour. Defaults to `colorScheme.primary`.
  final Color? color;

  /// Remaining-track colour. Defaults to a faint tint of [color].
  final Color? trackColor;

  @override
  State<ExpressiveWavyCircularProgress> createState() =>
      _ExpressiveWavyCircularProgressState();
}

class _ExpressiveWavyCircularProgressState
    extends State<ExpressiveWavyCircularProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  bool get _reduce => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = widget.color ?? scheme.primary;
    final track = widget.trackColor ?? color.withValues(alpha: 0.18);
    final reduce = _reduce;

    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _WavyRingPainter(
            value: widget.value.clamp(0.0, 1.0),
            phase: reduce ? 0 : _c.value,
            amplitude: reduce ? 0 : widget.amplitude,
            waves: widget.waves,
            thickness: widget.thickness,
            color: color,
            track: track,
          ),
        ),
      ),
    );
  }
}

class _WavyRingPainter extends CustomPainter {
  _WavyRingPainter({
    required this.value,
    required this.phase,
    required this.amplitude,
    required this.waves,
    required this.thickness,
    required this.color,
    required this.track,
  });

  final double value;
  final double phase;
  final double amplitude;
  final double waves;
  final double thickness;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = (size.shortestSide - thickness) / 2 - amplitude;
    if (radius <= 0) return;

    const start = -math.pi / 2;
    final sweep = value * 2 * math.pi;
    final gap = (thickness + 3) / radius;

    // Remaining track.
    if (value < 1) {
      final trackStart = start + sweep + gap;
      final trackSweep = (2 * math.pi - sweep) - 2 * gap;
      if (trackSweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: radius),
          trackStart,
          trackSweep,
          false,
          Paint()
            ..color = track
            ..style = PaintingStyle.stroke
            ..strokeWidth = thickness
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
      }
    }

    if (value <= 0) return;
    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final path = Path();
    final steps = math.max(2, (sweep / (math.pi / 120)).round());
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = start + sweep * t;
      final r = amplitude <= 0
          ? radius
          : radius +
              amplitude * math.sin(waves * sweep * t + phase * 2 * math.pi);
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
  bool shouldRepaint(_WavyRingPainter old) =>
      old.value != value ||
      old.phase != phase ||
      old.amplitude != amplitude ||
      old.color != color ||
      old.track != track;
}
