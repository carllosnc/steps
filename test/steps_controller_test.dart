import 'package:flutter_test/flutter_test.dart';
import 'package:steps/steps.dart';

void main() {
  group('StepsController', () {
    test('exposes the initial state', () {
      final controller = StepsController(totalSteps: 3);

      expect(controller.currentStep, 0);
      expect(controller.totalSteps, 3);
      expect(controller.isFirstStep, isTrue);
      expect(controller.isLastStep, isFalse);
      expect(controller.canGoNext, isTrue);
      expect(controller.canGoPrevious, isFalse);

      controller.dispose();
    });

    test('supports a custom initial step', () {
      final controller = StepsController(initialStep: 2, totalSteps: 3);

      expect(controller.currentStep, 2);
      expect(controller.isFirstStep, isFalse);
      expect(controller.isLastStep, isTrue);
      expect(controller.canGoNext, isFalse);
      expect(controller.canGoPrevious, isTrue);

      controller.dispose();
    });

    test('asserts a valid total number of steps', () {
      expect(
        () => StepsController(totalSteps: 0),
        throwsAssertionError,
      );
      expect(
        () => StepsController(totalSteps: -1),
        throwsAssertionError,
      );
    });

    test('asserts a valid initial step', () {
      expect(
        () => StepsController(initialStep: -1, totalSteps: 3),
        throwsAssertionError,
      );
      expect(
        () => StepsController(initialStep: 3, totalSteps: 3),
        throwsAssertionError,
      );
    });

    test('next advances and notifies listeners', () {
      final controller = StepsController(totalSteps: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.next();
      expect(controller.currentStep, 1);
      expect(notifications, 1);

      controller.next();
      expect(controller.currentStep, 2);
      expect(controller.isLastStep, isTrue);
      expect(notifications, 2);

      controller.dispose();
    });

    test('next does nothing on the last step', () {
      final controller = StepsController(initialStep: 2, totalSteps: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.next();

      expect(controller.currentStep, 2);
      expect(notifications, 0);

      controller.dispose();
    });

    test('previous goes back and notifies listeners', () {
      final controller = StepsController(initialStep: 2, totalSteps: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.previous();
      expect(controller.currentStep, 1);
      expect(notifications, 1);

      controller.previous();
      expect(controller.currentStep, 0);
      expect(controller.canGoPrevious, isFalse);
      expect(notifications, 2);

      controller.dispose();
    });

    test('previous does nothing on the first step', () {
      final controller = StepsController(totalSteps: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.previous();

      expect(controller.currentStep, 0);
      expect(notifications, 0);

      controller.dispose();
    });

    test('jumpTo updates the current step and notifies listeners', () {
      final controller = StepsController(totalSteps: 4);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.jumpTo(3);
      expect(controller.currentStep, 3);
      expect(notifications, 1);

      controller.jumpTo(1);
      expect(controller.currentStep, 1);
      expect(notifications, 2);

      controller.dispose();
    });

    test('jumpTo the current step does not notify listeners', () {
      final controller = StepsController(totalSteps: 4);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.jumpTo(0);

      expect(controller.currentStep, 0);
      expect(notifications, 0);

      controller.dispose();
    });

    test('jumpTo asserts an index in range', () {
      final controller = StepsController(totalSteps: 4);

      expect(() => controller.jumpTo(-1), throwsAssertionError);
      expect(() => controller.jumpTo(4), throwsAssertionError);

      controller.dispose();
    });

    test('setTotalSteps clamps the current step', () {
      final controller = StepsController(initialStep: 4, totalSteps: 5);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setTotalSteps(3);

      expect(controller.totalSteps, 3);
      expect(controller.currentStep, 2);
      expect(controller.isLastStep, isTrue);
      expect(notifications, 1);

      controller.dispose();
    });

    test('setTotalSteps grows the available steps', () {
      final controller = StepsController(initialStep: 2, totalSteps: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);

      expect(controller.canGoNext, isFalse);

      controller.setTotalSteps(6);

      expect(controller.totalSteps, 6);
      expect(controller.currentStep, 2);
      expect(controller.canGoNext, isTrue);
      expect(notifications, 1);

      controller.dispose();
    });

    test('setTotalSteps ignores the same total and asserts invalid values', () {
      final controller = StepsController(totalSteps: 3);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setTotalSteps(3);
      expect(notifications, 0);

      expect(() => controller.setTotalSteps(0), throwsAssertionError);

      controller.dispose();
    });

    test('toString reports the current state', () {
      final controller = StepsController(initialStep: 1, totalSteps: 3);

      expect(
        controller.toString(),
        'StepsController(currentStep: 1, totalSteps: 3)',
      );

      controller.dispose();
    });
  });
}
