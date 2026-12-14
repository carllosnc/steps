# AGENTS.md

Guidance for AI coding agents working in the `steps` Flutter package.

## Project Overview

`steps` is a Flutter UI package providing four step-based components built on a shared core:

- **Core (`lib/core/`)**:
  - `step_item.dart`: `StepItem` data model and `StepStatus` enum (`pending`, `active`, `completed`, `error`, `disabled`).
  - `steps_controller.dart`: `StepsController` (`ChangeNotifier` with `next()`, `previous()`, `jumpTo()`, `setTotalSteps()`).
  - `steps_theme.dart`: `StepsThemeData` and `StepsTheme` (`InheritedWidget`).
- **Components**:
  - `lib/manual/`: `ManualSteps` & `ManualScreen` — full-screen swipeable onboarding pages.
  - `lib/progress/`: `ProgressSteps` — progress-bar driven form/survey flows.
  - `lib/stepper/`: `StepperSteps` — horizontal or vertical multi-step wizards.
  - `lib/timeline/`: `TimelineSteps` — vertical status timelines and process logs.
- **Public entrypoint**: `lib/steps.dart` (all public symbols must be exported here).
- **Example app**: `example/` contains a gallery app demonstrating all components.

## Conventions

- **Theme & customization precedence**:
  `explicit widget parameter` -> `widget.theme` -> `StepsTheme.maybeOf(context)` -> Material `Theme.of(context)` defaults.
- **Backwards compatibility**: New parameters on existing widgets must be optional with sensible defaults.
- **Documentation**: All public classes, constructors, and public parameters should have `///` Dartdoc comments.
- **Tests**: Widget and unit tests live in `test/` and mirror `lib/` (`manual_steps_test.dart`, `progress_steps_test.dart`, `stepper_steps_test.dart`, `timeline_steps_test.dart`, `steps_controller_test.dart`, `steps_theme_test.dart`).

## Verification Commands

Run from the repository root (`D:\Projects\open\steps`):

```sh
flutter analyze
flutter test
```

Also verify the example app when changing public APIs:

```sh
cd example && flutter analyze
```
