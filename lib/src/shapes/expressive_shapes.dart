import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:material_new_shapes/material_new_shapes.dart';

/// A handle on the Material 3 Expressive polygon shapes.
///
/// Clip to these via [ShapeClip] or outline components with them via
/// [ExpressiveShapeBorder]; the third-party `material_new_shapes` package stays
/// confined to this adapter.
enum ExpressiveShape {
  cookie,
  sunny,
  clover,
  square,
  pill,
  circle,
  // The M3 LoadingIndicator morph set (androidx LoadingIndicator.kt).
  oval,
  pentagon,
  cookie4Sided,
  cookie9Sided,
  softBurst,
}

RoundedPolygon _polygonFor(ExpressiveShape shape) => switch (shape) {
      ExpressiveShape.cookie => MaterialShapes.cookie7Sided,
      ExpressiveShape.sunny => MaterialShapes.sunny,
      ExpressiveShape.clover => MaterialShapes.clover4Leaf,
      ExpressiveShape.square => MaterialShapes.square,
      ExpressiveShape.pill => MaterialShapes.pill,
      ExpressiveShape.circle => MaterialShapes.circle,
      ExpressiveShape.oval => MaterialShapes.oval,
      ExpressiveShape.pentagon => MaterialShapes.pentagon,
      ExpressiveShape.cookie4Sided => MaterialShapes.cookie4Sided,
      ExpressiveShape.cookie9Sided => MaterialShapes.cookie9Sided,
      ExpressiveShape.softBurst => MaterialShapes.softBurst,
    };

/// Builds the raw (normalised, 0..1) path for [shape], or a morph from [from]
/// to [shape] at [t]. Normalised polygons share a 0..1 box, so a morph between
/// them stays stable in scale across `t` (no "breathing").
Path _rawPath(ExpressiveShape shape, {ExpressiveShape? from, double t = 1}) {
  final to = _polygonFor(shape);
  if (from == null || t >= 1) return to.normalized().toPath();
  return Morph(
    _polygonFor(from).normalized(),
    to.normalized(),
  ).toPath(progress: t);
}

/// Scales [raw] uniformly (by its own bounds) to fill [rect]'s shorter side and
/// centres it within [rect] — robust regardless of the shape's native coords
/// (some Material polygons exceed the 0..1 box).
Path fitExpressivePath(Path raw, Rect rect) {
  final bounds = raw.getBounds();
  final span = bounds.longestSide;
  if (span <= 0) return raw;
  final scale = rect.shortestSide / span;
  final tx =
      rect.left + (rect.width - bounds.width * scale) / 2 - bounds.left * scale;
  final ty =
      rect.top + (rect.height - bounds.height * scale) / 2 - bounds.top * scale;
  // Column-major 4x4 affine: uniform scale + translate. (Avoids the
  // deprecated Matrix4.translate/scale helpers.)
  final matrix = Float64List.fromList(<double>[
    scale, 0, 0, 0, //
    0, scale, 0, 0, //
    0, 0, 1, 0, //
    tx, ty, 0, 1, //
  ]);
  return raw.transform(matrix);
}

/// Clips [child] to an expressive polygon, optionally morphing from [from] to
/// [shape] by [t] (0..1) — e.g. a circle that morphs into a cookie on
/// selection. The shape is fit (uniformly, centred) to the child's box, so a
/// roughly-square box keeps the polygon undistorted.
class ShapeClip extends StatelessWidget {
  const ShapeClip({
    required this.shape,
    required this.child,
    this.from,
    this.t = 1,
    super.key,
  });

  /// Target shape (at [t] == 1).
  final ExpressiveShape shape;

  /// Optional start shape to morph from (at [t] == 0). Null = no morph.
  final ExpressiveShape? from;
  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _ExpressiveClipper(
        shape: shape,
        from: from,
        t: t.clamp(0.0, 1.0),
      ),
      child: child,
    );
  }
}

class _ExpressiveClipper extends CustomClipper<Path> {
  _ExpressiveClipper({required this.shape, required this.t, this.from});

  final ExpressiveShape shape;
  final ExpressiveShape? from;
  final double t;

  @override
  Path getClip(Size size) =>
      fitExpressivePath(_rawPath(shape, from: from, t: t), Offset.zero & size);

  @override
  bool shouldReclip(_ExpressiveClipper oldClipper) =>
      oldClipper.t != t || oldClipper.shape != shape || oldClipper.from != from;
}

/// An [OutlinedBorder] backed by an expressive polygon, so the M3E shapes can
/// be used wherever a `ShapeBorder` is expected — `Material(shape:)`,
/// `Card(shape:)`, button `shape:`, `decoration: ShapeDecoration(shape:)` — not
/// only as a clip. `material_new_shapes` ships geometry → `Path` only and no
/// `ShapeBorder`, so this wrapper bridges the gap (the third-party import stays
/// inside this adapter).
///
/// Optionally morphs from [from] to [shape] at [t]; lerp between two
/// [ExpressiveShapeBorder]s of the same target shape just scales the side.
class ExpressiveShapeBorder extends OutlinedBorder {
  const ExpressiveShapeBorder(
    this.shape, {
    this.from,
    this.t = 1,
    super.side = BorderSide.none,
  });

  final ExpressiveShape shape;
  final ExpressiveShape? from;
  final double t;

  Path _path(Rect rect) => fitExpressivePath(
      _rawPath(shape, from: from, t: t.clamp(0.0, 1.0)), rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final inset = side.strokeInset;
    return _path(inset == 0 ? rect : rect.deflate(inset));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  ExpressiveShapeBorder copyWith({
    BorderSide? side,
    ExpressiveShape? shape,
    ExpressiveShape? from,
    double? t,
  }) {
    return ExpressiveShapeBorder(
      shape ?? this.shape,
      from: from ?? this.from,
      t: t ?? this.t,
      side: side ?? this.side,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      ExpressiveShapeBorder(shape, from: from, t: this.t, side: side.scale(t));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is ExpressiveShapeBorder && a.shape == shape && a.from == from) {
      return ExpressiveShapeBorder(
        shape,
        from: from,
        t: this.t,
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is ExpressiveShapeBorder && b.shape == shape && b.from == from) {
      return ExpressiveShapeBorder(
        shape,
        from: from,
        t: this.t,
        side: BorderSide.lerp(side, b.side, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressiveShapeBorder &&
      other.shape == shape &&
      other.from == from &&
      other.t == t &&
      other.side == side;

  @override
  int get hashCode => Object.hash(shape, from, t, side);
}
