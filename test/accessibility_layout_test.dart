import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

void main() {
  Widget wrapWithRtlAndScale(Widget child) {
    return MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(400, 800),
          textScaler: TextScaler.linear(2.0),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      ),
    );
  }

  final sampleSteps = [
    const StepItem(
      title: 'Step one',
      subtitle: 'First subtitle',
      content: Text('First content'),
      status: StepStatus.completed,
      timestamp: '09:00',
    ),
    const StepItem(
      title: 'Step two',
      subtitle: 'Second subtitle',
      content: Text('Second content'),
      status: StepStatus.active,
      timestamp: '10:30',
    ),
    const StepItem(
      title: 'Step three',
      subtitle: 'Third subtitle',
      content: Text('Third content'),
      status: StepStatus.pending,
      timestamp: '12:00',
    ),
  ];

  testWidgets('ManualSteps renders without overflow under RTL and 2x scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithRtlAndScale(
        ManualSteps(
          onExit: () {},
          screens: [
            ManualScreen(
              content: const Center(child: Text('Welcome')),
            ),
            ManualScreen(
              content: const Center(child: Text('Get started')),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Welcome'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProgressSteps renders without overflow under RTL and 2x scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithRtlAndScale(ProgressSteps(steps: sampleSteps)),
    );

    expect(find.text('First content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'StepperSteps horizontal and vertical render without overflow under RTL and 2x scale',
    (tester) async {
      await tester.pumpWidget(
        wrapWithRtlAndScale(
          StepperSteps(direction: Axis.horizontal, steps: sampleSteps),
        ),
      );
      expect(find.text('First content'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        wrapWithRtlAndScale(
          StepperSteps(direction: Axis.vertical, steps: sampleSteps),
        ),
      );
      expect(find.text('First content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('TimelineSteps renders without overflow under RTL and 2x scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapWithRtlAndScale(TimelineSteps(steps: sampleSteps)),
    );

    expect(find.text('Step one'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
