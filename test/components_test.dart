import 'package:expressive_m3/expressive_m3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('ExpressiveButtonGroup', () {
    testWidgets('lays out all segments', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveButtonGroup(
            children: <Widget>[
              FilledButton(onPressed: () {}, child: const Text('Day')),
              FilledButton(onPressed: () {}, child: const Text('Week')),
              FilledButton(onPressed: () {}, child: const Text('Month')),
            ],
          ),
        ),
      );
      expect(find.text('Day'), findsOneWidget);
      expect(find.text('Week'), findsOneWidget);
      expect(find.text('Month'), findsOneWidget);
    });
  });

  group('ExpressiveSplitButton', () {
    testWidgets('shows the label and opens its menu', (tester) async {
      var primary = 0;
      await tester.pumpWidget(
        _app(
          ExpressiveSplitButton(
            label: const Text('Save'),
            onPressed: () => primary++,
            menuChildren: <Widget>[
              MenuItemButton(
                onPressed: () {},
                child: const Text('Save as draft'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Save'), findsOneWidget);

      await tester.tap(find.text('Save'));
      expect(primary, 1);

      // Trailing chevron opens the menu.
      await tester.tap(find.byIcon(Icons.arrow_drop_down));
      await tester.pumpAndSettle();
      expect(find.text('Save as draft'), findsOneWidget);
    });
  });

  group('ExpressiveFabMenu', () {
    testWidgets('opens to reveal items and closes on selection', (
      tester,
    ) async {
      var picked = '';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            floatingActionButton: ExpressiveFabMenu(
              items: <ExpressiveFabMenuItem>[
                ExpressiveFabMenuItem(
                  icon: const Icon(Icons.edit),
                  label: 'Edit',
                  onPressed: () => picked = 'edit',
                ),
                ExpressiveFabMenuItem(
                  icon: const Icon(Icons.share),
                  label: 'Share',
                  onPressed: () => picked = 'share',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Edit'), findsNothing);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);

      await tester.tap(find.text('Share'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(picked, 'share');
      expect(find.text('Edit'), findsNothing);
    });
  });

  group('ExpressiveToolbar', () {
    testWidgets('renders its actions', (tester) async {
      await tester.pumpWidget(
        _app(
          ExpressiveToolbar(
            children: <Widget>[
              IconButton(onPressed: () {}, icon: const Icon(Icons.undo)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.redo)),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.undo), findsOneWidget);
      expect(find.byIcon(Icons.redo), findsOneWidget);
    });
  });

  group('wavy progress', () {
    testWidgets('linear animates normally and freezes under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 200,
            child: ExpressiveWavyLinearProgress(value: 0.5),
          ),
        ),
      );
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 200,
                  child: ExpressiveWavyLinearProgress(value: 0.5),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('circular renders and freezes under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const ExpressiveWavyCircularProgress(value: 0.4)),
      );
      expect(find.byType(ExpressiveWavyCircularProgress), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);

      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(child: ExpressiveWavyCircularProgress(value: 0.4)),
            ),
          ),
        ),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
