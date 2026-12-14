import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('StepsExampleApp renders gallery and opens each demo route', (
    tester,
  ) async {
    await tester.pumpWidget(const StepsExampleApp());

    for (final label in [
      'Manual steps',
      'Progress steps',
      'Stepper steps - horizontal',
      'Stepper steps - vertical',
      'Timeline steps',
    ]) {
      await tester.scrollUntilVisible(find.text(label), 200);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(find.byType(Scaffold).first)).pop();
      await tester.pumpAndSettle();
    }
  });
}
