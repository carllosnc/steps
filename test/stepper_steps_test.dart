import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

List<StepItem> _steps() {
  return const [
    StepItem(
      title: 'Account',
      subtitle: 'Create your account',
      content: Text('Account form'),
    ),
    StepItem(
      title: 'Profile',
      subtitle: 'Tell us about you',
      content: Text('Profile form'),
    ),
    StepItem(
      title: 'Review',
      subtitle: 'Confirm the details',
      content: Text('Review form'),
    ),
  ];
}

Widget _app(StepperSteps steps) {
  return MaterialApp(home: Scaffold(body: steps));
}

Finder _node(int index) => find.byKey(Key('stepper-steps-node-$index'));

bool _contains(Finder parent, IconData icon) {
  return find
      .descendant(of: parent, matching: find.byIcon(icon))
      .evaluate()
      .isNotEmpty;
}

void main() {
  testWidgets('renders a horizontal flow with the active content', (
    tester,
  ) async {
    await tester.pumpWidget(_app(StepperSteps(steps: _steps())));

    expect(find.byKey(const Key('stepper-steps-horizontal')), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);
    expect(find.text('Account form'), findsOneWidget);
    expect(find.text('Profile form'), findsNothing);
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('stepper-steps-back')),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('advances and goes back in a horizontal flow', (tester) async {
    await tester.pumpWidget(_app(StepperSteps(steps: _steps())));

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    expect(find.text('Profile form'), findsOneWidget);
    expect(find.text('Account form'), findsNothing);
    expect(_contains(_node(0), Icons.check), isTrue);
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('stepper-steps-back')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byKey(const Key('stepper-steps-back')));
    await tester.pump();

    expect(find.text('Account form'), findsOneWidget);
    expect(find.text('Profile form'), findsNothing);
  });

  testWidgets('renders a vertical flow and expands the active step inline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(StepperSteps(steps: _steps(), direction: Axis.vertical)),
    );

    expect(find.byKey(const Key('stepper-steps-vertical')), findsOneWidget);
    expect(find.byKey(const Key('stepper-steps-horizontal')), findsNothing);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(
      find.byKey(const Key('stepper-steps-content-0')),
      findsOneWidget,
    );
    expect(find.text('Account form'), findsOneWidget);
    expect(find.text('Profile form'), findsNothing);

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    expect(
      find.byKey(const Key('stepper-steps-content-0')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('stepper-steps-content-1')),
      findsOneWidget,
    );
    expect(find.text('Profile form'), findsOneWidget);
    expect(find.text('Account form'), findsNothing);
  });

  testWidgets('renders completed, error and disabled statuses', (tester) async {
    const steps = [
      StepItem(
        title: 'Completed',
        status: StepStatus.completed,
        content: Text('Completed content'),
      ),
      StepItem(title: 'Failed', status: StepStatus.error),
      StepItem(title: 'Locked', status: StepStatus.disabled),
    ];

    var tapped = -1;
    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: steps,
          onStepTapped: (index) => tapped = index,
        ),
      ),
    );

    expect(_contains(_node(0), Icons.check), isTrue);
    expect(_contains(_node(1), Icons.close), isTrue);
    expect(_contains(_node(2), Icons.close), isFalse);

    await tester.tap(find.byKey(const Key('stepper-steps-step-2')));
    await tester.pump();

    expect(tapped, -1);
    expect(find.text('Completed content'), findsOneWidget);
  });

  testWidgets('canContinue blocks advancing to the next step', (tester) async {
    final visited = <int>[];
    var completed = false;

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          canContinue: (currentStep) {
            visited.add(currentStep);
            return currentStep != 0;
          },
          onCompleted: () => completed = true,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    expect(find.text('Account form'), findsOneWidget);
    expect(find.text('Profile form'), findsNothing);
    expect(visited, contains(0));
    expect(completed, isFalse);
  });

  testWidgets('calls onStepTapped and jumps to the tapped step', (
    tester,
  ) async {
    final tapped = <int>[];

    await tester.pumpWidget(
      _app(
        StepperSteps(steps: _steps(), onStepTapped: tapped.add),
      ),
    );

    await tester.tap(find.byKey(const Key('stepper-steps-step-1')));
    await tester.pump();

    expect(tapped, [1]);
    expect(find.text('Profile form'), findsOneWidget);
  });

  testWidgets('does not jump when allowStepTapping is false', (tester) async {
    final tapped = <int>[];

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          allowStepTapping: false,
          onStepTapped: tapped.add,
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('stepper-steps-step-1')));
    await tester.pump();

    expect(tapped, isEmpty);
    expect(find.text('Account form'), findsOneWidget);
  });

  testWidgets('calls onCompleted on the last step', (tester) async {
    var completed = false;

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          initialStep: 2,
          finishLabel: 'Send',
          onCompleted: () => completed = true,
        ),
      ),
    );

    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Review form'), findsOneWidget);

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    expect(completed, isTrue);
    expect(find.text('Review form'), findsOneWidget);
  });

  testWidgets('uses an external controller', (tester) async {
    final controller = StepsController(initialStep: 1, totalSteps: 3);

    await tester.pumpWidget(
      _app(StepperSteps(steps: _steps(), controller: controller)),
    );

    expect(find.text('Profile form'), findsOneWidget);

    controller.jumpTo(2);
    await tester.pump();

    expect(find.text('Review form'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('syncs an external controller with the steps length', (
    tester,
  ) async {
    final controller = StepsController(totalSteps: 5);

    await tester.pumpWidget(
      _app(StepperSteps(steps: _steps(), controller: controller)),
    );

    expect(controller.totalSteps, 3);

    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('uses the provided colors for nodes and connectors', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          activeColor: Colors.purple,
          completedColor: Colors.teal,
        ),
      ),
    );

    final activeNode = tester.widget<Container>(_node(0));
    final decoration = activeNode.decoration! as BoxDecoration;

    expect(decoration.color, Colors.purple);

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    final completedNode = tester.widget<Container>(_node(0));
    expect(
      (completedNode.decoration! as BoxDecoration).color,
      Colors.teal,
    );
  });

  testWidgets('throws a StateError when steps is empty', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: StepperSteps(steps: []))),
    );

    expect(tester.takeException(), isA<StateError>());
  });

  testWidgets('supports a custom node builder', (tester) async {
    final statuses = <StepStatus>[];

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          nodeBuilder: (context, step, index, status) {
            statuses.add(status);
            return Container(
              key: Key('custom-node-$index'),
              width: 24,
              height: 24,
              color: status == StepStatus.active ? Colors.red : Colors.grey,
            );
          },
        ),
      ),
    );

    expect(find.byKey(const Key('custom-node-0')), findsOneWidget);
    expect(find.byKey(const Key('custom-node-1')), findsOneWidget);
    expect(find.byKey(const Key('custom-node-2')), findsOneWidget);
    expect(statuses, [
      StepStatus.active,
      StepStatus.pending,
      StepStatus.pending,
    ]);
  });

  testWidgets('supports a custom connector builder', (tester) async {
    final connectors = <int>[];
    final directions = <Axis>[];

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          connectorBuilder: (context, index, isCompleted, direction) {
            connectors.add(index);
            directions.add(direction);
            return Container(
              key: Key('custom-connector-$index'),
              width: 16,
              height: 4,
              color: isCompleted ? Colors.green : Colors.grey,
            );
          },
        ),
      ),
    );

    expect(connectors, [0, 1]);
    expect(directions, [Axis.horizontal, Axis.horizontal]);
    expect(find.byKey(const Key('custom-connector-0')), findsOneWidget);
    expect(find.byKey(const Key('custom-connector-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    expect(
      tester
          .widget<Container>(find.byKey(const Key('custom-connector-0')))
          .color,
      Colors.green,
    );
  });

  testWidgets('supports custom labels and content', (tester) async {
    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          labelBuilder: (context, step, index, status) {
            return Text(
              'Label ${step.title}',
              key: Key('custom-label-$index'),
            );
          },
          contentBuilder: (context, step, index) {
            return Text('Body ${step.title}');
          },
        ),
      ),
    );

    expect(find.byKey(const Key('custom-label-0')), findsOneWidget);
    expect(find.text('Label Account'), findsOneWidget);
    expect(find.text('Body Account'), findsOneWidget);
    expect(find.text('Account form'), findsNothing);
    expect(find.byKey(const Key('stepper-steps-title-0')), findsNothing);

    await tester.tap(find.byKey(const Key('stepper-steps-next')));
    await tester.pump();

    expect(find.text('Body Profile'), findsOneWidget);
  });

  testWidgets('supports a custom controls builder', (tester) async {
    var lastStep = false;

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          controlsBuilder: (
            context,
            controller,
            onContinue,
            onPrevious,
            isLastStep,
          ) {
            lastStep = isLastStep;
            return Row(
              children: [
                TextButton(
                  key: const Key('custom-back'),
                  onPressed: onPrevious,
                  child: const Text('Back'),
                ),
                TextButton(
                  key: const Key('custom-continue'),
                  onPressed: onContinue,
                  child: const Text('Continue'),
                ),
              ],
            );
          },
        ),
      ),
    );

    expect(find.byKey(const Key('stepper-steps-next')), findsNothing);
    expect(lastStep, isFalse);

    await tester.tap(find.byKey(const Key('custom-continue')));
    await tester.pump();

    expect(find.text('Profile form'), findsOneWidget);

    await tester.tap(find.byKey(const Key('custom-back')));
    await tester.pump();

    expect(find.text('Account form'), findsOneWidget);
  });

  testWidgets('applies padding, node size, line width and pending color', (
    tester,
  ) async {
    const padding = EdgeInsets.all(10);

    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          padding: padding,
          nodeSize: 40,
          lineWidth: 4,
          pendingColor: Colors.amber,
        ),
      ),
    );

    final node = tester.widget<Container>(_node(0));
    final connector = tester.widget<Container>(
      find.byKey(const Key('stepper-steps-connector-0')),
    );
    final horizontal = find.byKey(const Key('stepper-steps-horizontal'));
    final outerPadding = tester.widget<Padding>(
      find.ancestor(of: horizontal, matching: find.byType(Padding)).first,
    );

    expect(node.constraints?.maxWidth, 40);
    expect(node.constraints?.maxHeight, 40);
    expect(connector.constraints?.maxHeight, 4);
    expect(connector.color, Colors.amber);
    expect(outerPadding.padding, padding);
  });

  testWidgets('applies node and line sizes from the theme', (tester) async {
    await tester.pumpWidget(
      _app(
        StepperSteps(
          steps: _steps(),
          theme: const StepsThemeData(
            nodeSize: 44,
            lineWidth: 5,
            pendingColor: Colors.amber,
          ),
        ),
      ),
    );

    final node = tester.widget<Container>(_node(0));
    final connector = tester.widget<Container>(
      find.byKey(const Key('stepper-steps-connector-0')),
    );

    expect(node.constraints?.maxWidth, 44);
    expect(connector.constraints?.maxHeight, 5);
    expect(connector.color, Colors.amber);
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
        StepperSteps(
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
          .widget<FilledButton>(find.byKey(const Key('stepper-steps-next')))
          .style,
      primary,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('stepper-steps-back')))
          .style,
      secondary,
    );
  });
}
