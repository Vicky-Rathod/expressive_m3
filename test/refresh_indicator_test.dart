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

    // Idle: the indicator is not in the tree at all.
    expect(find.byType(ExpressiveLoadingIndicator), findsNothing);

    await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(refreshed, isTrue);
    expect(find.byType(ExpressiveLoadingIndicator), findsOneWidget);

    completer.complete();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Fully retracted once the refresh future completes.
    expect(find.byType(ExpressiveLoadingIndicator), findsNothing);
  });

  testWidgets('indicator is revealed progressively while dragging', (
    tester,
  ) async {
    await tester.pumpWidget(host(onRefresh: () async {}));

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    // Well short of the 120px trigger distance, but past touch slop.
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump();

    expect(find.byType(ExpressiveLoadingIndicator), findsOneWidget);

    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a pull short of triggerDistance cancels without refreshing', (
    tester,
  ) async {
    var refreshed = false;
    await tester.pumpWidget(
      host(
        onRefresh: () async {
          refreshed = true;
        },
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await gesture.moveBy(const Offset(0, 60));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(refreshed, isFalse);
    expect(find.byType(ExpressiveLoadingIndicator), findsNothing);
  });
}
