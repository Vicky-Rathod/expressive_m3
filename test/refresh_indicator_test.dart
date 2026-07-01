import 'dart:async';

import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host({
    required Future<void> Function() onRefresh,
    double edgeOffset = 0,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: ExpressiveRefreshIndicator(
          onRefresh: onRefresh,
          edgeOffset: edgeOffset,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: 20,
            itemBuilder: (_, i) => SizedBox(height: 60, child: Text('item $i')),
          ),
        ),
      ),
    );
  }

  testWidgets('never renders the stock circular RefreshProgressIndicator', (
    tester,
  ) async {
    final completer = Completer<void>();
    await tester.pumpWidget(host(onRefresh: () => completer.future));

    expect(find.byType(RefreshProgressIndicator), findsNothing);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(RefreshProgressIndicator), findsNothing);

    completer.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('pull arms onRefresh and reveals the shape-morphing indicator', (
    tester,
  ) async {
    final completer = Completer<void>();
    var refreshed = false;
    await tester.pumpWidget(
      host(
        onRefresh: () {
          refreshed = true;
          return completer.future;
        },
      ),
    );

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(refreshed, isTrue);
    expect(find.byType(ExpressiveLoadingIndicator), findsOneWidget);
    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      1.0,
    );

    completer.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(
      tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
      0.0,
    );
  });
}
