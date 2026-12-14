import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

Color? _nodeBorderColor(WidgetTester tester, int index) {
  final node = tester.widget<Container>(
    find.byKey(Key('timeline-steps-node-$index')),
  );
  final decoration = node.decoration! as BoxDecoration;
  final border = decoration.border! as Border;
  return border.top.color;
}

Color? _nodeFillColor(WidgetTester tester, int index) {
  final node = tester.widget<Container>(
    find.byKey(Key('timeline-steps-node-$index')),
  );
  final decoration = node.decoration! as BoxDecoration;
  return decoration.color;
}

const _activeStep = [
  StepItem(title: 'Active step', status: StepStatus.active),
];

const _completedStep = [
  StepItem(title: 'Completed step', status: StepStatus.completed),
];

Widget _activeApp({
  Color? inheritedColor,
  StepsThemeData? theme,
  Color? activeColor,
}) {
  Widget child = TimelineSteps(
    steps: _activeStep,
    theme: theme,
    activeColor: activeColor,
  );
  if (inheritedColor != null) {
    child = StepsTheme(
      data: StepsThemeData(activeColor: inheritedColor),
      child: child,
    );
  }
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  group('StepsThemeData', () {
    test('copyWith replaces only the provided fields', () {
      const base = StepsThemeData(
        activeColor: Colors.red,
        nodeSize: 24,
        lineWidth: 2,
        dotSpacing: 12,
      );

      final copy = base.copyWith(
        activeColor: Colors.blue,
        titleStyle: const TextStyle(fontSize: 18),
      );

      expect(copy.activeColor, Colors.blue);
      expect(copy.nodeSize, 24);
      expect(copy.lineWidth, 2);
      expect(copy.dotSpacing, 12);
      expect(copy.titleStyle?.fontSize, 18);
      expect(base.activeColor, Colors.red);
      expect(base.titleStyle, isNull);
    });

    test('merge lets non-null values from other win', () {
      const base = StepsThemeData(
        activeColor: Colors.red,
        nodeSize: 24,
      );
      const other = StepsThemeData(
        activeColor: Colors.blue,
        lineWidth: 3,
      );

      final merged = base.merge(other);

      expect(merged.activeColor, Colors.blue);
      expect(merged.nodeSize, 24);
      expect(merged.lineWidth, 3);
      expect(base.activeColor, Colors.red);
      expect(base.lineWidth, isNull);
    });

    test('merge returns the same instance for null', () {
      const base = StepsThemeData(activeColor: Colors.red);

      expect(base.merge(null), same(base));
    });

    test('supports value equality and hashCode', () {
      const first = StepsThemeData(
        activeColor: Colors.red,
        nodeSize: 24,
        titleStyle: TextStyle(fontWeight: FontWeight.w600),
      );
      const second = StepsThemeData(
        activeColor: Colors.red,
        nodeSize: 24,
        titleStyle: TextStyle(fontWeight: FontWeight.w600),
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first == const StepsThemeData(), isFalse);
    });
  });

  group('StepsTheme', () {
    testWidgets('maybeOf returns null and of returns empty data without scope',
        (
      tester,
    ) async {
      late StepsThemeData? maybe;
      late StepsThemeData of;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              maybe = StepsTheme.maybeOf(context);
              of = StepsTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(maybe, isNull);
      expect(of, const StepsThemeData());
    });

    testWidgets('of returns the closest theme data', (tester) async {
      late StepsThemeData data;

      await tester.pumpWidget(
        MaterialApp(
          home: StepsTheme(
            data: const StepsThemeData(activeColor: Colors.teal),
            child: Builder(
              builder: (context) {
                data = StepsTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );

      expect(data.activeColor, Colors.teal);
    });

    testWidgets('notifies descendants when the theme data changes', (
      tester,
    ) async {
      Widget build(Color color) {
        return MaterialApp(
          home: Scaffold(
            body: StepsTheme(
              data: StepsThemeData(completedColor: color),
              child: const TimelineSteps(steps: _completedStep),
            ),
          ),
        );
      }

      await tester.pumpWidget(build(Colors.red));
      expect(_nodeFillColor(tester, 0), Colors.red);

      await tester.pumpWidget(build(Colors.blue));
      expect(_nodeFillColor(tester, 0), Colors.blue);
    });

    testWidgets('widget theme overrides the inherited theme', (tester) async {
      await tester.pumpWidget(
        _activeApp(
          inheritedColor: Colors.indigo,
          theme: const StepsThemeData(activeColor: Colors.orange),
        ),
      );

      expect(_nodeBorderColor(tester, 0), Colors.orange);
    });

    testWidgets('explicit parameters override widget and inherited themes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _activeApp(
          inheritedColor: Colors.indigo,
          theme: const StepsThemeData(activeColor: Colors.orange),
          activeColor: Colors.purple,
        ),
      );

      expect(_nodeBorderColor(tester, 0), Colors.purple);
    });

    testWidgets('inherited theme is used when no widget theme is set', (
      tester,
    ) async {
      await tester.pumpWidget(_activeApp(inheritedColor: Colors.indigo));

      expect(_nodeBorderColor(tester, 0), Colors.indigo);
    });
  });
}
