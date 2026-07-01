import 'dart:math' as math;

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _criticalDamping(double mass, double stiffness) =>
    2 * math.sqrt(mass * stiffness);

void main() {
  group('ExpressiveSpringScheme', () {
    test('expressive spatial springs are under-damped (allow overshoot)', () {
      // ratio < 1 → damping below critical → the spring overshoots.
      final s = ExpressiveSpringScheme.expressive.spatialFast;
      expect(s.damping, lessThan(_criticalDamping(s.mass, s.stiffness)));
    });

    test('effects springs are critically damped (no overshoot)', () {
      // ratio == 1 → damping == 2*sqrt(mass*stiffness).
      final s = ExpressiveSpringScheme.expressive.effectsDefault;
      expect(
        s.damping,
        closeTo(_criticalDamping(s.mass, s.stiffness), 0.001),
      );
    });
  });

  group('MotionSchemeScope', () {
    testWidgets('defaults to the expressive scheme when absent', (
      tester,
    ) async {
      late ExpressiveSpringScheme resolved;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            resolved = MotionSchemeScope.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(resolved, same(ExpressiveSpringScheme.expressive));
    });

    testWidgets('exposes an overridden scheme to descendants', (tester) async {
      late ExpressiveSpringScheme resolved;
      await tester.pumpWidget(
        MotionSchemeScope(
          scheme: ExpressiveSpringScheme.standard,
          child: Builder(
            builder: (context) {
              resolved = MotionSchemeScope.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved, same(ExpressiveSpringScheme.standard));
    });
  });

  group('ExpressiveTextTheme', () {
    test('matches the M3 2021 display-large metrics', () {
      final s = ExpressiveTextTheme.base.displayLarge!;
      expect(s.fontSize, 57);
      expect(s.fontWeight, FontWeight.w400);
      expect(s.letterSpacing, -0.25);
    });

    test('numericId applies tabular figures + a slashed zero', () {
      const style = TextStyle();
      final features = style.numericId.fontFeatures!;
      expect(features, contains(const FontFeature.tabularFigures()));
      expect(features, contains(const FontFeature.slashedZero()));
    });
  });

  group('ExpressiveMotion.durationOf', () {
    testWidgets('collapses to zero under reduced motion', (tester) async {
      late Duration reduced;
      late Duration normal;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) {
              reduced = ExpressiveMotion.durationOf(
                context,
                ExpressiveMotion.entrance,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Builder(
            builder: (context) {
              normal = ExpressiveMotion.durationOf(
                context,
                ExpressiveMotion.entrance,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      expect(reduced, Duration.zero);
      expect(normal, ExpressiveMotion.entrance);
    });
  });
}
