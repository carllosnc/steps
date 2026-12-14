/// A collection of step based Flutter widgets.
///
/// The package provides four variations that share the same building blocks
/// ([StepItem], [StepStatus] and [StepsController]):
///
/// * [ManualSteps]: full screen, swipeable onboarding pages.
/// * [ProgressSteps]: compact progress-bar driven form and survey flows.
/// * [StepperSteps]: classic horizontal or vertical multi-step wizards.
/// * [TimelineSteps]: vertical status timelines and process logs.
library;

export 'core/step_item.dart';
export 'core/steps_controller.dart';
export 'core/steps_theme.dart';
export 'manual/manual_screen.dart';
export 'manual/manual_steps.dart';
export 'progress/progress_steps.dart';
export 'stepper/stepper_steps.dart';
export 'timeline/timeline_steps.dart';
