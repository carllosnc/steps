import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

List<StepItem> _timelineSteps() {
  return const [
    StepItem(
      title: 'Order placed',
      subtitle: 'We received your order',
      timestamp: '09:24',
      status: StepStatus.completed,
      content: Text('Receipt sent by email'),
    ),
    StepItem(
      title: 'Shipped',
      subtitle: 'On its way to you',
      timestamp: '11:02',
      status: StepStatus.active,
    ),
    StepItem(
      title: 'Delivered',
      timestamp: '13:40',
      status: StepStatus.pending,
    ),
    StepItem(
      title: 'Return requested',
      status: StepStatus.error,
    ),
    StepItem(
      title: 'Archived',
      status: StepStatus.disabled,
    ),
  ];
}

Widget _app(TimelineSteps timeline) {
  return MaterialApp(
    home: Scaffold(body: timeline),
  );
}

void main() {
  testWidgets('renders titles, subtitles, timestamps and content', (
    tester,
  ) async {
    await tester.pumpWidget(_app(TimelineSteps(steps: _timelineSteps())));

    expect(find.byKey(const Key('timeline-steps-list')), findsOneWidget);
    expect(find.text('Order placed'), findsOneWidget);
    expect(find.text('Shipped'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.text('Return requested'), findsOneWidget);
    expect(find.text('Archived'), findsOneWidget);
    expect(find.text('We received your order'), findsOneWidget);
    expect(find.text('On its way to you'), findsOneWidget);
    expect(find.text('09:24'), findsOneWidget);
    expect(find.text('11:02'), findsOneWidget);
    expect(find.text('13:40'), findsOneWidget);
    expect(find.text('Receipt sent by email'), findsOneWidget);
    expect(find.byKey(const Key('timeline-steps-node-0')), findsOneWidget);
    expect(find.byKey(const Key('timeline-steps-node-4')), findsOneWidget);
  });

  testWidgets('renders status specific nodes and connector lines', (
    tester,
  ) async {
    await tester.pumpWidget(_app(TimelineSteps(steps: _timelineSteps())));

    expect(
      find.descendant(
        of: find.byKey(const Key('timeline-steps-node-0')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('timeline-steps-node-3')),
        matching: find.byIcon(Icons.close),
      ),
      findsOneWidget,
    );

    for (var index = 0; index < 4; index++) {
      expect(
        find.byKey(Key('timeline-steps-line-$index')),
        findsOneWidget,
        reason: 'Every step except the last one has a connector line.',
      );
    }
    expect(find.byKey(const Key('timeline-steps-line-4')), findsNothing);
  });

  testWidgets('calls onStepTapped with the tapped index', (tester) async {
    final tapped = <int>[];

    await tester.pumpWidget(
      _app(
        TimelineSteps(steps: _timelineSteps(), onStepTapped: tapped.add),
      ),
    );

    await tester.tap(find.byKey(const Key('timeline-steps-item-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('timeline-steps-item-3')));
    await tester.pump();

    expect(tapped, [1, 3]);
  });

  testWidgets('items are not tappable when onStepTapped is null', (
    tester,
  ) async {
    await tester.pumpWidget(_app(TimelineSteps(steps: _timelineSteps())));

    final inkWell = tester.widget<InkWell>(
      find.byKey(const Key('timeline-steps-item-0')),
    );

    expect(inkWell.onTap, isNull);
  });

  testWidgets('forwards shrinkWrap and physics to the list', (tester) async {
    const physics = NeverScrollableScrollPhysics();

    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          shrinkWrap: true,
          physics: physics,
        ),
      ),
    );

    final list = tester.widget<ListView>(
      find.byKey(const Key('timeline-steps-list')),
    );

    expect(list.shrinkWrap, isTrue);
    expect(list.physics, physics);
  });

  testWidgets('honours custom colors, node size and line width', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          activeColor: Colors.purple,
          completedColor: Colors.teal,
          errorColor: Colors.orange,
          pendingColor: Colors.grey,
          nodeSize: 40,
          lineWidth: 4,
        ),
      ),
    );

    final completedNode = tester.widget<Container>(
      find.byKey(const Key('timeline-steps-node-0')),
    );
    expect(completedNode.constraints?.maxWidth, 40);
    expect(
      (completedNode.decoration! as BoxDecoration).color,
      Colors.teal,
    );

    final line = tester.widget<Container>(
      find.byKey(const Key('timeline-steps-line-0')),
    );
    expect(line.constraints?.maxWidth, 4);
    expect(line.color, Colors.teal);
  });

  testWidgets('renders an empty timeline without errors', (tester) async {
    await tester.pumpWidget(_app(const TimelineSteps(steps: [])));

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('timeline-steps-list')), findsOneWidget);
  });

  testWidgets('supports custom node and connector builders', (tester) async {
    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          nodeBuilder: (context, step, index) {
            return Container(
              key: Key('custom-node-$index'),
              width: 20,
              height: 20,
              color: Colors.pink,
            );
          },
          connectorBuilder: (context, step, index, isLast) {
            return Container(
              key: Key('custom-line-$index'),
              width: 6,
              color: Colors.blueGrey,
            );
          },
        ),
      ),
    );

    expect(find.byKey(const Key('custom-node-0')), findsOneWidget);
    expect(find.byKey(const Key('custom-node-4')), findsOneWidget);
    expect(find.byKey(const Key('timeline-steps-node-0')), findsOneWidget);
    expect(find.byKey(const Key('custom-line-0')), findsOneWidget);
    expect(find.byKey(const Key('custom-line-3')), findsOneWidget);
    expect(find.byKey(const Key('custom-line-4')), findsNothing);
  });

  testWidgets('supports custom content and timestamp builders', (tester) async {
    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          contentBuilder: (context, step, index) {
            return Text('Body ${step.title}');
          },
          timestampBuilder: (context, step, index) {
            return Text(
              'Time $index',
              key: Key('custom-timestamp-$index'),
            );
          },
        ),
      ),
    );

    expect(find.text('Body Order placed'), findsOneWidget);
    expect(find.text('Receipt sent by email'), findsNothing);
    expect(find.byKey(const Key('custom-timestamp-0')), findsOneWidget);
    expect(find.text('Time 0'), findsOneWidget);
    expect(find.text('09:24'), findsNothing);
  });

  testWidgets('supports a custom item builder', (tester) async {
    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          itemBuilder: (context, step, index) {
            return ListTile(
              key: Key('custom-item-$index'),
              title: Text('Custom ${step.title}'),
            );
          },
        ),
      ),
    );

    expect(find.byKey(const Key('custom-item-0')), findsOneWidget);
    expect(find.text('Custom Order placed'), findsOneWidget);
    expect(find.byKey(const Key('timeline-steps-node-0')), findsNothing);
    expect(find.byKey(const Key('timeline-steps-line-0')), findsNothing);
  });

  testWidgets('applies theme padding, connector color and geometry', (
    tester,
  ) async {
    const padding = EdgeInsets.all(8);

    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          theme: const StepsThemeData(
            padding: padding,
            connectorColor: Colors.pink,
            nodeSize: 40,
            lineWidth: 4,
          ),
        ),
      ),
    );

    final node = tester.widget<Container>(
      find.byKey(const Key('timeline-steps-node-0')),
    );
    final line = tester.widget<Container>(
      find.byKey(const Key('timeline-steps-line-0')),
    );
    final list = find.byKey(const Key('timeline-steps-list'));
    final outerPadding = tester.widget<Padding>(
      find.ancestor(of: list, matching: find.byType(Padding)).first,
    );

    expect(node.constraints?.maxWidth, 40);
    expect(line.constraints?.maxWidth, 4);
    expect(line.color, Colors.pink);
    expect(outerPadding.padding, padding);
  });

  testWidgets('explicit connector color overrides the theme', (tester) async {
    await tester.pumpWidget(
      _app(
        TimelineSteps(
          steps: _timelineSteps(),
          connectorColor: Colors.orange,
          theme: const StepsThemeData(connectorColor: Colors.pink),
        ),
      ),
    );

    final line = tester.widget<Container>(
      find.byKey(const Key('timeline-steps-line-0')),
    );

    expect(line.color, Colors.orange);
  });
}
