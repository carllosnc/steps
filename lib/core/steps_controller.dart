import 'package:flutter/foundation.dart';

/// Controls the currently visible step of a step based widget.
///
/// A [StepsController] stores the current step and the total number of steps.
/// It can be shared between widgets and application state, and notifies its
/// listeners whenever the current step (or the total number of steps) changes.
///
/// ```dart
/// final controller = StepsController(totalSteps: 3);
///
/// controller.next(); // 0 -> 1
/// controller.previous(); // 1 -> 0
/// controller.jumpTo(2); // 0 -> 2
/// ```
class StepsController extends ChangeNotifier {
  /// Creates a controller for [totalSteps] steps, starting at [initialStep].
  ///
  /// [totalSteps] must be greater than or equal to `1` and [initialStep] must
  /// be a valid index in the range `[0, totalSteps)`.
  StepsController({int initialStep = 0, required int totalSteps})
      : assert(
          totalSteps >= 1,
          'totalSteps must be greater than or equal to 1.',
        ),
        assert(
          initialStep >= 0 && initialStep < totalSteps,
          'initialStep must be in the range [0, totalSteps).',
        ),
        _currentStep = initialStep,
        _totalSteps = totalSteps;

  int _currentStep;
  int _totalSteps;

  /// The index of the currently visible step.
  int get currentStep => _currentStep;

  /// The total number of steps handled by this controller.
  int get totalSteps => _totalSteps;

  /// Whether there is a step after [currentStep].
  bool get canGoNext => _currentStep < _totalSteps - 1;

  /// Whether there is a step before [currentStep].
  bool get canGoPrevious => _currentStep > 0;

  /// Whether [currentStep] is the first step.
  bool get isFirstStep => _currentStep == 0;

  /// Whether [currentStep] is the last step.
  bool get isLastStep => _currentStep == _totalSteps - 1;

  /// Advances to the next step when possible and notifies listeners.
  void next() {
    if (!canGoNext) {
      return;
    }
    _currentStep += 1;
    notifyListeners();
  }

  /// Goes back to the previous step when possible and notifies listeners.
  void previous() {
    if (!canGoPrevious) {
      return;
    }
    _currentStep -= 1;
    notifyListeners();
  }

  /// Jumps directly to [step] and notifies listeners when it changed.
  ///
  /// [step] must be a valid index in the range `[0, totalSteps)`.
  void jumpTo(int step) {
    assert(
      step >= 0 && step < _totalSteps,
      'step must be in the range [0, totalSteps).',
    );
    if (step < 0 || step >= _totalSteps || step == _currentStep) {
      return;
    }
    _currentStep = step;
    notifyListeners();
  }

  /// Updates the total number of steps.
  ///
  /// When the new [total] is smaller than the current step, the current step is
  /// clamped to the new last step. [total] must be greater than or equal to `1`.
  void setTotalSteps(int total) {
    assert(total >= 1, 'total must be greater than or equal to 1.');
    if (total < 1 || total == _totalSteps) {
      return;
    }
    _totalSteps = total;
    if (_currentStep > _totalSteps - 1) {
      _currentStep = _totalSteps - 1;
    }
    notifyListeners();
  }

  @override
  String toString() =>
      'StepsController(currentStep: $_currentStep, totalSteps: $_totalSteps)';
}
