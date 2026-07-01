import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

/// A page transition using the Material 3 **shared-axis (X)** pattern, via the
/// official `animations` package. The incoming route slides in along the
/// horizontal axis and fades through while the outgoing route fades/slides out
/// — the recognizable M3 forward/backward motion between hierarchy levels.
///
/// Crucially, [SharedAxisTransition.fillColor] paints the theme **surface**
/// behind the moving pages, so the slide never exposes the black void behind
/// the navigator. Honours reduced-motion by collapsing to a plain cross-fade.
///
/// Wire it into [ThemeData.pageTransitionsTheme] (see
/// [expressivePageTransitionsTheme]) so every pushed route shares one motion
/// language.
class ExpressivePageTransitionsBuilder extends PageTransitionsBuilder {
  const ExpressivePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return FadeTransition(opacity: animation, child: child);
    }
    return SharedAxisTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      transitionType: SharedAxisTransitionType.horizontal,
      fillColor: Theme.of(context).colorScheme.surface,
      child: child,
    );
  }
}

/// Applies [ExpressivePageTransitionsBuilder] across every platform so route
/// transitions look identical on Android, iOS and desktop.
const PageTransitionsTheme expressivePageTransitionsTheme =
    PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.android: ExpressivePageTransitionsBuilder(),
    TargetPlatform.iOS: ExpressivePageTransitionsBuilder(),
    TargetPlatform.macOS: ExpressivePageTransitionsBuilder(),
    TargetPlatform.windows: ExpressivePageTransitionsBuilder(),
    TargetPlatform.linux: ExpressivePageTransitionsBuilder(),
    TargetPlatform.fuchsia: ExpressivePageTransitionsBuilder(),
  },
);
