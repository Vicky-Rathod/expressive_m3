import 'package:flutter/material.dart';

import '../motion/expressive_motion.dart';

/// One action in an [ExpressiveFabMenu].
@immutable
class ExpressiveFabMenuItem {
  const ExpressiveFabMenuItem({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Widget icon;
  final String label;
  final VoidCallback onPressed;
}

/// Material 3 Expressive **FAB menu** — a floating action button that expands
/// into a column of labelled mini-actions over a scrim, then collapses back.
///
/// Drop it into `Scaffold.floatingActionButton`. The items animate in with a
/// staggered fade + rise (emphasized easing) and the FAB icon morphs to a close
/// icon while open. Honours reduced-motion by opening/closing instantly.
class ExpressiveFabMenu extends StatefulWidget {
  const ExpressiveFabMenu({
    required this.items,
    this.icon = const Icon(Icons.add),
    this.closeIcon = const Icon(Icons.close),
    this.tooltip,
    super.key,
  });

  /// The actions revealed when the menu opens.
  final List<ExpressiveFabMenuItem> items;

  /// The closed-state FAB icon.
  final Widget icon;

  /// The open-state FAB icon.
  final Widget closeIcon;

  /// Tooltip for the FAB.
  final String? tooltip;

  @override
  State<ExpressiveFabMenu> createState() => _ExpressiveFabMenuState();
}

class _ExpressiveFabMenuState extends State<ExpressiveFabMenu>
    with SingleTickerProviderStateMixin {
  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: ExpressiveMotion.entrance,
  );
  bool _open = false;

  bool get _reduceMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  void _toggle() => _open ? _close() : _openMenu();

  void _openMenu() {
    setState(() => _open = true);
    _portal.show();
    if (_reduceMotion) {
      _anim.value = 1;
    } else {
      _anim.forward();
    }
  }

  void _close() {
    setState(() => _open = false);
    if (_reduceMotion) {
      _anim.value = 0;
      _portal.hide();
    } else {
      _anim.reverse().whenComplete(() {
        if (mounted && !_open) _portal.hide();
      });
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OverlayPortal(
        controller: _portal,
        overlayChildBuilder: _buildOverlay,
        child: FloatingActionButton(
          heroTag: null,
          tooltip: widget.tooltip,
          onPressed: _toggle,
          child: AnimatedSwitcher(
            duration: ExpressiveMotion.press,
            transitionBuilder: (child, anim) => RotationTransition(
              turns: Tween<double>(begin: 0.5, end: 1).animate(anim),
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: KeyedSubtree(
              key: ValueKey<bool>(_open),
              child: _open ? widget.closeIcon : widget.icon,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final scrim = Theme.of(context).colorScheme.scrim;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: FadeTransition(
            opacity: _anim,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _close,
              child: ColoredBox(color: scrim.withValues(alpha: 0.32)),
            ),
          ),
        ),
        CompositedTransformFollower(
          link: _link,
          targetAnchor: Alignment.topRight,
          followerAnchor: Alignment.bottomRight,
          offset: const Offset(0, -16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (var i = 0; i < widget.items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FabMenuItemView(
                    animation: _anim,
                    // Bottom-most item leads the stagger.
                    order: widget.items.length - 1 - i,
                    total: widget.items.length,
                    item: widget.items[i],
                    onSelected: () {
                      _close();
                      widget.items[i].onPressed();
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FabMenuItemView extends AnimatedWidget {
  const _FabMenuItemView({
    required this.animation,
    required this.order,
    required this.total,
    required this.item,
    required this.onSelected,
  }) : super(listenable: animation);

  final Animation<double> animation;
  final int order;
  final int total;
  final ExpressiveFabMenuItem item;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Stagger: each item starts a little after the previous one.
    final start = total <= 1 ? 0.0 : (order / total) * 0.4;
    final raw = ((animation.value - start) / (1 - start)).clamp(0.0, 1.0);
    final t = ExpressiveMotion.enter.transform(raw);

    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 12),
        // The whole item — label pill + mini FAB — is one tap target.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onSelected,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Material(
                color: scheme.surfaceContainerHigh,
                elevation: 3,
                shape: const StadiumBorder(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Text(
                    item.label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: scheme.secondaryContainer,
                elevation: 3,
                shape: const CircleBorder(),
                child: SizedBox.square(
                  dimension: 48,
                  child: IconTheme.merge(
                    data: IconThemeData(color: scheme.onSecondaryContainer),
                    child: Center(child: item.icon),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
