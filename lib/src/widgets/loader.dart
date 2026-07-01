import 'package:flutter/material.dart';

import 'loading_indicator.dart';

/// A single loading indicator for every loading state — page `loading:`
/// branches, in-button spinners, dense rows — so the look stays uniform.
///
/// Full-screen / section loaders ([ExpressiveLoader.centered]) render the M3
/// Expressive **shape-morphing loading indicator** ([ExpressiveLoadingIndicator]);
/// compact spots ([ExpressiveLoader.inline] / the default) render a small
/// circular spinner. Callers tune size / colour here, never the treatment.
class ExpressiveLoader extends StatelessWidget {
  const ExpressiveLoader({this.size, this.strokeWidth, this.color, super.key})
      : _center = false;

  /// `Center`-wrapped loader — the default for a page or section's `loading:`
  /// state that should sit in the middle of its space.
  const ExpressiveLoader.centered({
    this.size,
    this.strokeWidth,
    this.color,
    super.key,
  }) : _center = true;

  /// Compact spinner sized to sit inside a button or a dense row: [size]dp
  /// square (default 20) with a 2dp stroke.
  const ExpressiveLoader.inline({this.size = 20, this.color, super.key})
      : strokeWidth = 2,
        _center = false;

  /// Square dimension of the indicator. Null lets it take the ambient
  /// `CircularProgressIndicator` default size.
  final double? size;
  final double? strokeWidth;
  final Color? color;
  final bool _center;

  @override
  Widget build(BuildContext context) {
    // Full-screen / section loaders get the M3E shape-morphing indicator, in
    // its contained (tonal-disc) variant.
    if (_center) {
      return ExpressiveLoadingIndicator(
        size: size ?? 48,
        color: color,
        contained: true,
      );
    }
    // Inline / default: a compact circular spinner.
    Widget indicator = CircularProgressIndicator(
      strokeWidth: strokeWidth ?? 4.0,
      color: color,
    );
    final dimension = size;
    if (dimension != null) {
      indicator = SizedBox(
        width: dimension,
        height: dimension,
        child: indicator,
      );
    }
    return indicator;
  }
}
