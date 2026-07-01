import 'package:flutter/material.dart';

import '../theme/radius.dart';

/// The two Material 3 Expressive toolbar treatments.
enum ExpressiveToolbarVariant {
  /// A rounded, elevated bar that hovers over content (typically bottom-centre,
  /// with a margin around it).
  floating,

  /// A flatter bar meant to sit flush against an edge (e.g. docked at the
  /// bottom, spanning the width).
  docked,
}

/// Material 3 Expressive **toolbar** — a compact container of actions (usually
/// `IconButton`s) in a [floating] pill or a [docked] bar, horizontal or
/// vertical.
///
/// It only owns the surface (shape, tone, elevation, padding, spacing); the
/// [children] keep their own behaviour. Position it yourself (e.g. inside an
/// `Align`/`Positioned`, or `Scaffold.bottomNavigationBar`).
class ExpressiveToolbar extends StatelessWidget {
  const ExpressiveToolbar({
    required this.children,
    this.variant = ExpressiveToolbarVariant.floating,
    this.direction = Axis.horizontal,
    this.color,
    this.padding,
    this.spacing = 4,
    super.key,
  });

  /// The toolbar actions, in order.
  final List<Widget> children;

  /// Floating (rounded, elevated) or docked (flatter) treatment.
  final ExpressiveToolbarVariant variant;

  /// Row (horizontal) or column (vertical) layout.
  final Axis direction;

  /// Surface tint. Defaults to a surface-container tone.
  final Color? color;

  /// Inner padding around the actions.
  final EdgeInsetsGeometry? padding;

  /// Gap between actions.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final floating = variant == ExpressiveToolbarVariant.floating;
    final horizontal = direction == Axis.horizontal;

    final fill = color ??
        (floating ? scheme.surfaceContainer : scheme.surfaceContainerHigh);
    final ShapeBorder shape = floating
        ? const StadiumBorder()
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
          );
    final resolvedPadding = padding ??
        (horizontal
            ? const EdgeInsets.symmetric(horizontal: 8, vertical: 4)
            : const EdgeInsets.symmetric(horizontal: 4, vertical: 8));

    final content = horizontal
        ? Row(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing,
            children: children,
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            spacing: spacing,
            children: children,
          );

    return Material(
      color: fill,
      elevation: floating ? 3 : 1,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: resolvedPadding, child: content),
    );
  }
}
