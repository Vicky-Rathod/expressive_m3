import 'package:flutter/material.dart';

import '../theme/radius.dart';
import 'pressable_scale.dart';

/// Material 3 Expressive **button group** — a connected row (or column) of
/// buttons that share one continuous shape: the outer corners are fully rounded
/// while the inner corners between segments are squared, so the group reads as a
/// single control. Each segment springs on press via [PressableScale].
///
/// Pass ready-made buttons (or any tappable widgets) as [children]; the group
/// only owns the shared shape + layout, so the children keep their own taps and
/// colours. Set [connected] to `false` for a spaced group of separate buttons.
class ExpressiveButtonGroup extends StatelessWidget {
  const ExpressiveButtonGroup({
    required this.children,
    this.direction = Axis.horizontal,
    this.connected = true,
    this.expanded = false,
    this.spacing = 8,
    this.outerRadius = ExpressiveRadius.pill,
    this.innerRadius = ExpressiveRadius.sm,
    super.key,
  });

  /// The segments, in order. Usually `FilledButton`/`OutlinedButton`s.
  final List<Widget> children;

  /// Row (horizontal) or column (vertical) layout.
  final Axis direction;

  /// When true the segments touch with squared inner corners (one continuous
  /// shape); when false they are separate, fully-rounded buttons spaced by
  /// [spacing].
  final bool connected;

  /// Stretch every segment to an equal share of the main axis.
  final bool expanded;

  /// Gap between segments when [connected] is `false`.
  final double spacing;

  /// The rounded outer corners of the whole group.
  final double outerRadius;

  /// The (near-square) inner corners between connected segments.
  final double innerRadius;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final horizontal = direction == Axis.horizontal;
    // Connected groups keep a 2dp hairline between segments (M3E), separate
    // groups use the requested spacing.
    final gap = connected ? 2.0 : spacing;
    final outer = Radius.circular(outerRadius);
    final inner = Radius.circular(connected ? innerRadius : outerRadius);

    final segments = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        segments.add(
          SizedBox(width: horizontal ? gap : 0, height: horizontal ? 0 : gap),
        );
      }
      final first = i == 0;
      final last = i == children.length - 1;
      final radius = horizontal
          ? BorderRadius.horizontal(
              left: first ? outer : inner,
              right: last ? outer : inner,
            )
          : BorderRadius.vertical(
              top: first ? outer : inner,
              bottom: last ? outer : inner,
            );
      Widget segment = PressableScale(
        child: ClipRRect(borderRadius: radius, child: children[i]),
      );
      if (expanded) segment = Expanded(child: segment);
      segments.add(segment);
    }

    final mainSize = expanded ? MainAxisSize.max : MainAxisSize.min;
    return horizontal
        ? Row(mainAxisSize: mainSize, children: segments)
        : Column(mainAxisSize: mainSize, children: segments);
  }
}

/// Material 3 Expressive **split button** — a primary action joined to a small
/// trailing segment that opens a menu. The two segments share one shape (the
/// join is squared); the trailing chevron rotates while the menu is open.
class ExpressiveSplitButton extends StatefulWidget {
  const ExpressiveSplitButton({
    required this.label,
    required this.onPressed,
    required this.menuChildren,
    this.leading,
    this.outerRadius = ExpressiveRadius.pill,
    this.innerRadius = ExpressiveRadius.sm,
    super.key,
  });

  /// The main action's label.
  final Widget label;

  /// The main action. Null disables the leading segment.
  final VoidCallback? onPressed;

  /// The menu entries revealed by the trailing segment (e.g. `MenuItemButton`s).
  final List<Widget> menuChildren;

  /// Optional leading icon on the main action.
  final Widget? leading;

  /// The rounded outer corners of the whole control.
  final double outerRadius;

  /// The (near-square) inner corners at the join.
  final double innerRadius;

  @override
  State<ExpressiveSplitButton> createState() => _ExpressiveSplitButtonState();
}

class _ExpressiveSplitButtonState extends State<ExpressiveSplitButton> {
  @override
  Widget build(BuildContext context) {
    final outer = Radius.circular(widget.outerRadius);
    final inner = Radius.circular(widget.innerRadius);
    final leadingShape = RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.horizontal(
        start: outer,
        end: inner,
      ).resolve(Directionality.of(context)),
    );
    final trailingShape = RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.horizontal(
        start: inner,
        end: outer,
      ).resolve(Directionality.of(context)),
    );

    final leadingChild = widget.leading == null
        ? widget.label
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              widget.leading!,
              const SizedBox(width: 8),
              widget.label,
            ],
          );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        PressableScale(
          child: FilledButton(
            onPressed: widget.onPressed,
            style: FilledButton.styleFrom(shape: leadingShape),
            child: leadingChild,
          ),
        ),
        const SizedBox(width: 2),
        MenuAnchor(
          menuChildren: widget.menuChildren,
          builder: (context, controller, _) {
            return PressableScale(
              child: FilledButton(
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                style: FilledButton.styleFrom(
                  shape: trailingShape,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: AnimatedRotation(
                  turns: controller.isOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.arrow_drop_down),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
