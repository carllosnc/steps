import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

List<ManualScreen> _screens([int count = 3]) {
  return [
    for (var index = 0; index < count; index++)
      ManualScreen(
        backgroundColor: Colors.primaries[index % Colors.primaries.length],
        content: Center(child: Text('Screen $index')),
      ),
  ];
}

Widget _app(ManualSteps steps) {
  return MaterialApp(home: Scaffold(body: steps));
}

Color? _dotColor(WidgetTester tester, int index) {
  final container = tester.widget<Container>(
    find.byKey(Key('manual-steps-dot-$index')),
  );
  return (container.decoration as BoxDecoration?)?.color;
}

IconButton _iconButton(WidgetTester tester, String key) {
  return tester.widget<IconButton>(find.byKey(Key(key)));
}

void main() {
  testWidgets('renders the stack, page view, dots and controls', (
    tester,
  ) async {
    await tester.pumpWidget(_app(ManualSteps(screens: _screens())));

    expect(find.byKey(const Key('manual-steps-stack')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-items')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-controls')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-dot-0')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-dot-1')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-dot-2')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-exit')), findsNothing);
    expect(find.byKey(const Key('manual-steps-skip')), findsNothing);
  });

  testWidgets('throws a StateError with less than two screens', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ManualSteps(screens: []))),
    );
    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('throws a StateError with a single screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ManualSteps(screens: _screens(1))),
      ),
    );
    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets(
      'uses the selected color for the active dot and the default '
      'color for the inactive dots', (tester) async {
    await tester.pumpWidget(_app(ManualSteps(screens: _screens())));

    expect(_dotColor(tester, 0), Colors.black);
    expect(_dotColor(tester, 1), Colors.white);
    expect(_dotColor(tester, 2), Colors.white);
  });

  testWidgets('honours custom dot colors', (tester) async {
    await tester.pumpWidget(
      _app(
        ManualSteps(
          screens: _screens(),
          dotColor: Colors.grey,
          selectedDotColor: Colors.blue,
        ),
      ),
    );

    expect(_dotColor(tester, 0), Colors.blue);
    expect(_dotColor(tester, 1), Colors.grey);
    expect(_dotColor(tester, 2), Colors.grey);
  });

  testWidgets('starts on initialPage when provided', (tester) async {
    await tester.pumpWidget(
      _app(ManualSteps(screens: _screens(4), initialPage: 2)),
    );

    expect(_dotColor(tester, 2), Colors.black);
    expect(_iconButton(tester, 'manual-steps-previous').onPressed, isNotNull);
  });

  testWidgets('navigates forward and backward with the controls', (
    tester,
  ) async {
    final pages = <int>[];
    await tester.pumpWidget(
      _app(ManualSteps(screens: _screens(), onPageChanged: pages.add)),
    );

    expect(
      _iconButton(tester, 'manual-steps-previous').onPressed,
      isNull,
      reason: 'The previous button must be disabled on the first page.',
    );

    await tester.tap(find.byKey(const Key('manual-steps-next')));
    await tester.pumpAndSettle();

    expect(_dotColor(tester, 1), Colors.black);
    expect(_dotColor(tester, 0), Colors.white);
    expect(_iconButton(tester, 'manual-steps-previous').onPressed, isNotNull);
    expect(pages, [1]);

    await tester.tap(find.byKey(const Key('manual-steps-previous')));
    await tester.pumpAndSettle();

    expect(_dotColor(tester, 0), Colors.black);
    expect(pages, [1, 0]);
  });

  testWidgets('shows the exit button on the last page and calls onExit', (
    tester,
  ) async {
    var exited = false;

    await tester.pumpWidget(
      _app(
        ManualSteps(
          screens: _screens(2),
          onExit: () => exited = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('manual-steps-next')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('manual-steps-next')), findsNothing);
    expect(find.byKey(const Key('manual-steps-exit')), findsOneWidget);

    await tester.tap(find.byKey(const Key('manual-steps-exit')));
    await tester.pump();

    expect(exited, isTrue);
  });

  testWidgets('shows the skip button and calls onSkip', (tester) async {
    var skipped = false;

    await tester.pumpWidget(
      _app(
        ManualSteps(
          screens: _screens(),
          onSkip: () => skipped = true,
          skipText: const Text('Later'),
        ),
      ),
    );

    expect(find.text('Later'), findsOneWidget);

    await tester.tap(find.byKey(const Key('manual-steps-skip')));
    await tester.pump();

    expect(skipped, isTrue);
  });

  testWidgets('hides the skip button on the last page', (tester) async {
    await tester.pumpWidget(
      _app(
        ManualSteps(screens: _screens(2), onSkip: () {}),
      ),
    );

    expect(find.byKey(const Key('manual-steps-skip')), findsOneWidget);

    await tester.tap(find.byKey(const Key('manual-steps-next')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('manual-steps-skip')), findsNothing);
  });

  testWidgets('jumps to a page when a dot is tapped', (tester) async {
    await tester.pumpWidget(_app(ManualSteps(screens: _screens(4))));

    await tester.tap(find.byKey(const Key('manual-steps-dot-3')));
    await tester.pumpAndSettle();

    expect(_dotColor(tester, 3), Colors.black);
    expect(find.byKey(const Key('manual-steps-exit')), findsOneWidget);
  });

  testWidgets('does not jump to a page when allowDotTap is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(ManualSteps(screens: _screens(4), allowDotTap: false)),
    );

    await tester.tap(find.byKey(const Key('manual-steps-dot-2')));
    await tester.pumpAndSettle();

    expect(_dotColor(tester, 0), Colors.black);
    expect(_dotColor(tester, 2), Colors.white);
  });

  testWidgets('keeps an external controller in sync', (tester) async {
    final controller = StepsController(totalSteps: 3);

    await tester.pumpWidget(
      _app(ManualSteps(screens: _screens(), controller: controller)),
    );

    expect(controller.currentStep, 0);

    await tester.tap(find.byKey(const Key('manual-steps-next')));
    await tester.pumpAndSettle();
    expect(controller.currentStep, 1);

    controller.jumpTo(2);
    await tester.pumpAndSettle();

    expect(_dotColor(tester, 2), Colors.black);
    expect(find.byKey(const Key('manual-steps-exit')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('syncs the controller total steps with the screens', (
    tester,
  ) async {
    final controller = StepsController(totalSteps: 6);

    await tester.pumpWidget(
      _app(ManualSteps(screens: _screens(2), controller: controller)),
    );

    expect(controller.totalSteps, 2);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('works inside a constrained, non fullscreen container', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 480,
              child: ManualSteps(screens: _screens(5)),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('manual-steps-controls')), findsOneWidget);
    expect(find.byKey(const Key('manual-steps-dot-4')), findsOneWidget);
  });

  testWidgets('supports const construction for backward compatibility', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ManualSteps(
            screens: [
              ManualScreen(content: Text('First')),
              ManualScreen(content: Text('Second')),
            ],
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('manual-steps-stack')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('applies the background color', (tester) async {
    await tester.pumpWidget(
      _app(ManualSteps(screens: _screens(), backgroundColor: Colors.indigo)),
    );

    final items = tester.widget<Container>(
      find.byKey(const Key('manual-steps-items')),
    );

    expect(items.color, Colors.indigo);
  });
}
