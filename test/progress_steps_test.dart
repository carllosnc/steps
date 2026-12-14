import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

List<StepItem> _steps() {
  return const [
    StepItem(
      title: 'Account',
      subtitle: 'Choose a username',
      content: Text('Account form'),
    ),
    StepItem(
      title: 'Profile',
      subtitle: 'Tell us about you',
      content: Text('Profile form'),
    ),
    StepItem(
      title: 'Review',
      subtitle: 'Check your details',
      content: Text('Review form'),
    ),
  ];
}

Widget _app(ProgressSteps steps) {
  return MaterialApp(home: Scaffold(body: steps));
}

void main() {
  testWidgets('renders the segmented progress bar by default', (tester) async {
    await tester.pumpWidget(_app(ProgressSteps(steps: _steps())));

    expect(find.byKey(const Key('progress-steps-segmented')), findsOneWidget);
    expect(find.byKey(const Key('progress-steps-continuous')), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.byKey(const Key('progress-steps-segment-0')), findsOneWidget);
    expect(find.byKey(const Key('progress-steps-segment-1')), findsOneWidget);
    expect(find.byKey(const Key('progress-steps-segment-2')), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Choose a username'), findsOneWidget);
    expect(find.text('Account form'), findsOneWidget);
  });

  testWidgets('renders a continuous progress bar when segmented is false', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), segmented: false)),
    );

    expect(find.byKey(const Key('progress-steps-segmented')), findsNothing);
    expect(find.byKey(const Key('progress-steps-continuous')), findsOneWidget);

    final indicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(indicator.value, closeTo(1 / 3, 0.0001));
  });

  testWidgets('can hide the step counter', (tester) async {
    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), showStepCounter: false)),
    );

    expect(find.byKey(const Key('progress-steps-counter')), findsNothing);
  });

  testWidgets('navigates forward and backward, reporting step changes', (
    tester,
  ) async {
    final changes = <int>[];
    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), onStepChanged: changes.add)),
    );

    final backButton = tester.widget<OutlinedButton>(
      find.byKey(const Key('progress-steps-back')),
    );
    expect(backButton.onPressed, isNull);

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    expect(find.text('Profile form'), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('progress-steps-back')),
          )
          .onPressed,
      isNotNull,
    );
    expect(changes, [1]);

    await tester.tap(find.byKey(const Key('progress-steps-back')));
    await tester.pump();

    expect(find.text('Account form'), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(changes, [1, 0]);
  });

  testWidgets('updates the continuous bar while advancing', (tester) async {
    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), segmented: false)),
    );

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    final indicator = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(indicator.value, closeTo(2 / 3, 0.0001));
  });

  testWidgets('shows the finish label and calls onCompleted on the last step', (
    tester,
  ) async {
    var completed = false;

    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          initialStep: 2,
          onCompleted: () => completed = true,
        ),
      ),
    );

    expect(find.text('Finish'), findsOneWidget);
    expect(find.text('Review form'), findsOneWidget);

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    expect(completed, isTrue);
    expect(find.text('Review form'), findsOneWidget);
  });

  testWidgets('does not call onCompleted before the last step', (tester) async {
    var completed = false;

    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          onCompleted: () => completed = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    expect(completed, isFalse);
  });

  testWidgets('honours custom labels', (tester) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          previousLabel: 'Previous',
          nextLabel: 'Continue',
          finishLabel: 'Send',
        ),
      ),
    );

    expect(find.text('Previous'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('uses an external controller', (tester) async {
    final controller = StepsController(totalSteps: 3);

    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), controller: controller)),
    );

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();
    expect(controller.currentStep, 1);

    controller.jumpTo(2);
    await tester.pump();

    expect(find.text('Review form'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('uses the controller step when an external controller is given', (
    tester,
  ) async {
    final controller = StepsController(initialStep: 1, totalSteps: 3);

    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), controller: controller)),
    );

    expect(find.text('Profile form'), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('syncs an external controller with the steps length', (
    tester,
  ) async {
    final controller = StepsController(totalSteps: 8);

    await tester.pumpWidget(
      _app(ProgressSteps(steps: _steps(), controller: controller)),
    );

    expect(controller.totalSteps, 3);

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    expect(controller.currentStep, 2);
    expect(find.text('Finish'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('supports a custom header builder', (tester) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          headerBuilder: (context, currentStep, totalSteps) {
            return Text('Header $currentStep of $totalSteps');
          },
        ),
      ),
    );

    expect(find.text('Header 0 of 3'), findsOneWidget);
    expect(find.byKey(const Key('progress-steps-segmented')), findsNothing);
    expect(find.text('Account form'), findsOneWidget);
  });

  testWidgets('supports a custom controls builder', (tester) async {
    var advanced = false;

    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          controlsBuilder: (context, controller) {
            return TextButton(
              key: const Key('custom-next'),
              onPressed: () {
                advanced = true;
                controller.next();
              },
              child: const Text('Go'),
            );
          },
        ),
      ),
    );

    expect(find.byKey(const Key('progress-steps-next')), findsNothing);
    expect(find.byKey(const Key('progress-steps-back')), findsNothing);

    await tester.tap(find.byKey(const Key('custom-next')));
    await tester.pump();

    expect(advanced, isTrue);
    expect(find.text('Profile form'), findsOneWidget);
  });

  testWidgets('uses the provided colors', (tester) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          activeColor: Colors.purple,
          inactiveColor: Colors.grey,
        ),
      ),
    );

    final activeSegment = tester.widget<Container>(
      find.byKey(const Key('progress-steps-segment-0')),
    );
    final inactiveSegment = tester.widget<Container>(
      find.byKey(const Key('progress-steps-segment-1')),
    );

    expect((activeSegment.decoration! as BoxDecoration).color, Colors.purple);
    expect((inactiveSegment.decoration! as BoxDecoration).color, Colors.grey);
  });

  testWidgets('detaches from a replaced controller', (tester) async {
    final first = StepsController(totalSteps: 3);
    final second = StepsController(initialStep: 2, totalSteps: 3);
    final changes = <int>[];

    Widget build(StepsController controller) {
      return _app(
        ProgressSteps(
          steps: _steps(),
          controller: controller,
          onStepChanged: changes.add,
        ),
      );
    }

    await tester.pumpWidget(build(first));
    await tester.pumpWidget(build(second));

    expect(find.text('Review form'), findsOneWidget);

    first.next();
    await tester.pump();

    expect(find.text('Review form'), findsOneWidget);
    expect(changes, isEmpty);

    await tester.pumpWidget(const SizedBox());
    first.dispose();
    second.dispose();
  });

  testWidgets('throws a StateError when steps is empty', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ProgressSteps(steps: []))),
    );

    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('supports a custom progress builder', (tester) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          progressBuilder: (context, currentStep, totalSteps) {
            return Text(
              'Progress $currentStep of $totalSteps',
              key: const Key('custom-progress'),
            );
          },
        ),
      ),
    );

    expect(find.text('Progress 0 of 3'), findsOneWidget);
    expect(
      find.byKey(const Key('progress-steps-segmented')),
      findsNothing,
    );
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Account form'), findsOneWidget);
  });

  testWidgets('supports a custom content builder', (tester) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          contentBuilder: (context, step, index) {
            return Text('Custom ${step.title} at $index');
          },
        ),
      ),
    );

    expect(find.text('Custom Account at 0'), findsOneWidget);
    expect(find.text('Account form'), findsNothing);

    await tester.tap(find.byKey(const Key('progress-steps-next')));
    await tester.pump();

    expect(find.text('Custom Profile at 1'), findsOneWidget);
  });

  testWidgets('applies padding, bar height and bar radius', (tester) async {
    const padding = EdgeInsets.all(12);

    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          padding: padding,
          progressBarHeight: 10,
          progressBarRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    );

    final column = find.byKey(const Key('progress-steps'));
    final outerPadding = tester.widget<Padding>(
      find.ancestor(of: column, matching: find.byType(Padding)).first,
    );
    final segment = tester.widget<Container>(
      find.byKey(const Key('progress-steps-segment-0')),
    );
    final decoration = segment.decoration! as BoxDecoration;

    expect(outerPadding.padding, padding);
    expect(segment.constraints?.maxHeight, 10);
    expect(decoration.borderRadius, BorderRadius.circular(4));
  });

  testWidgets('applies theme colors and text styles', (tester) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          theme: const StepsThemeData(
            activeColor: Colors.purple,
            inactiveColor: Colors.grey,
            titleStyle: TextStyle(fontSize: 28),
            subtitleStyle: TextStyle(fontSize: 14),
            counterStyle: TextStyle(fontSize: 11),
          ),
        ),
      ),
    );

    final activeSegment = tester.widget<Container>(
      find.byKey(const Key('progress-steps-segment-0')),
    );
    final inactiveSegment = tester.widget<Container>(
      find.byKey(const Key('progress-steps-segment-1')),
    );

    expect(
      (activeSegment.decoration! as BoxDecoration).color,
      Colors.purple,
    );
    expect(
      (inactiveSegment.decoration! as BoxDecoration).color,
      Colors.grey,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('progress-steps-title'))).style,
      const TextStyle(fontSize: 28),
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('progress-steps-subtitle')))
          .style,
      const TextStyle(fontSize: 14),
    );
    expect(
      tester
          .widget<Text>(find.byKey(const Key('progress-steps-counter')))
          .style,
      const TextStyle(fontSize: 11),
    );
  });

  testWidgets('uses theme lineWidth and borderRadius for the bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          theme: const StepsThemeData(
            lineWidth: 8,
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
        ),
      ),
    );

    final segment = tester.widget<Container>(
      find.byKey(const Key('progress-steps-segment-0')),
    );
    final decoration = segment.decoration! as BoxDecoration;

    expect(segment.constraints?.maxHeight, 8);
    expect(decoration.borderRadius, BorderRadius.circular(2));
  });

  testWidgets('applies primary and secondary button styles', (tester) async {
    const primary = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(Colors.black),
    );
    const secondary = ButtonStyle(
      foregroundColor: WidgetStatePropertyAll(Colors.blue),
    );

    await tester.pumpWidget(
      _app(
        ProgressSteps(
          steps: _steps(),
          theme: const StepsThemeData(
            primaryButtonStyle: primary,
            secondaryButtonStyle: secondary,
          ),
        ),
      ),
    );

    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('progress-steps-next')))
          .style,
      primary,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('progress-steps-back')))
          .style,
      secondary,
    );
  });
}
