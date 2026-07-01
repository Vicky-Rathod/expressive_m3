import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pins the "sweep plays on first appearance / on value increase, but NOT on a
/// mere scroll re-mount" contract for [CircularWavyProgress]. The intro sweep
/// runs a finite `AnimationController`, so `tester.hasRunningAnimations` is a
/// faithful proxy for "is a sweep playing right now".
void main() {
  Widget host({
    required bool show,
    required double value,
    required String id,
    bool reduceMotion = false,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: show
              ? CircularWavyProgress(value: value, animationId: id)
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  testWidgets('sweeps on first appearance, then settles', (tester) async {
    await tester.pumpWidget(host(show: true, value: 0.5, id: 'first'));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('does not replay on a scroll re-mount at the same value', (
    tester,
  ) async {
    await tester.pumpWidget(host(show: true, value: 0.5, id: 'scroll'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(show: false, value: 0.5, id: 'scroll'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(show: true, value: 0.5, id: 'scroll'));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('sweeps when it re-appears carrying a higher value', (
    tester,
  ) async {
    await tester.pumpWidget(host(show: true, value: 0.3, id: 'grew'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(show: false, value: 0.3, id: 'grew'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(show: true, value: 0.7, id: 'grew'));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('sweeps on an in-place increase but not on a decrease', (
    tester,
  ) async {
    await tester.pumpWidget(host(show: true, value: 0.3, id: 'inplace'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(show: true, value: 0.6, id: 'inplace'));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(show: true, value: 0.4, id: 'inplace'));
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('never sweeps under reduced motion', (tester) async {
    await tester.pumpWidget(
      host(show: true, value: 0.5, id: 'reduced', reduceMotion: true),
    );
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpAndSettle();
  });
}
