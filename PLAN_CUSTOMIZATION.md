# Customization Layer Plan for `steps`

## Goal
Add a comprehensive, backwards-compatible customization layer so every step component (`ManualSteps`, `ProgressSteps`, `StepperSteps`, `TimelineSteps`) is fully customizable via both declarative theme/style configuration and granular widget builders.

## 1. Shared Theme Layer (`lib/core/steps_theme.dart`)
- Create `StepsThemeData` with `const` constructor, `copyWith(...)`, and `merge(StepsThemeData? other)`:
  - Colors: `activeColor`, `completedColor`, `errorColor`, `pendingColor`, `disabledColor`, `inactiveColor`, `connectorColor`, `backgroundColor`
  - TextStyles: `titleStyle`, `subtitleStyle`, `counterStyle`, `timestampStyle`
  - Geometry & spacing: `padding`, `nodeSize`, `lineWidth`, `borderRadius`, `dotSize`, `activeDotSize`, `dotSpacing`
  - Button styles: `primaryButtonStyle`, `secondaryButtonStyle`, `textButtonStyle`
- Create `StepsTheme` (`InheritedWidget`) with static `StepsThemeData? maybeOf(BuildContext context)` and `StepsThemeData of(BuildContext context)` (returning `const StepsThemeData()` when none is in scope).
- Export `lib/core/steps_theme.dart` from `lib/steps.dart`.

## 2. Component Customization Upgrades (Backwards-Compatible)
Each component resolves styles in order: explicit widget parameter -> `widget.theme` -> `StepsTheme.maybeOf(context)` -> Material `Theme.of(context)` defaults.

### A. `ManualSteps` (`lib/manual/manual_steps.dart`)
- Add optional parameters:
  - `StepsThemeData? theme`
  - `ScrollPhysics? physics`
  - `double? dotSize`, `double? activeDotSize`, `double? dotSpacing`
  - `Widget? nextIcon`, `Widget? previousIcon`
  - `Widget Function(BuildContext context, int index, bool isActive, VoidCallback? onTap)? dotBuilder`
  - `Widget Function(BuildContext context, int currentPage, int totalPages, VoidCallback? onPrevious, VoidCallback? onNext, VoidCallback? onSkip, VoidCallback? onExit)? controlsBuilder`
  - `Widget Function(BuildContext context, ManualScreen screen, int index)? pageBuilder`

### B. `ProgressSteps` (`lib/progress/progress_steps.dart`)
- Add optional parameters:
  - `StepsThemeData? theme`
  - `EdgeInsetsGeometry? padding`
  - `double progressBarHeight = 6.0`
  - `BorderRadiusGeometry? progressBarRadius`
  - `Widget Function(BuildContext context, int currentStep, int totalSteps)? progressBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index)? contentBuilder`

### C. `StepperSteps` (`lib/stepper/stepper_steps.dart`)
- Add optional parameters:
  - `StepsThemeData? theme`
  - `EdgeInsetsGeometry? padding`
  - `double? nodeSize`, `double? lineWidth`
  - `Color? pendingColor`
  - `Widget Function(BuildContext context, StepItem step, int index, StepStatus effectiveStatus)? nodeBuilder`
  - `Widget Function(BuildContext context, int index, bool isCompleted, Axis direction)? connectorBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index, StepStatus effectiveStatus)? labelBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index)? contentBuilder`
  - `Widget Function(BuildContext context, StepsController controller, VoidCallback onContinue, VoidCallback onPrevious, bool isLastStep)? controlsBuilder`

### D. `TimelineSteps` (`lib/timeline/timeline_steps.dart`)
- Add optional parameters:
  - `StepsThemeData? theme`
  - `EdgeInsetsGeometry? padding`
  - `Color? connectorColor`
  - `Widget Function(BuildContext context, StepItem step, int index)? nodeBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index, bool isLast)? connectorBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index)? itemBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index)? contentBuilder`
  - `Widget Function(BuildContext context, StepItem step, int index)? timestampBuilder`

## 3. Example & Polish
- Fix the `Skip` button text contrast in `example/lib/main.dart` on the red `ManualSteps` page (e.g., white `Skip` text).
- Add a brief customization showcase in `example/lib/main.dart` (e.g., wrapping or styling one of the demos with `StepsTheme` / custom builders).
- Update `README.md` with a short "Customization & Theming" section.

## 4. Tests & Verification
- Add `test/steps_theme_test.dart` covering `StepsTheme` inheritance, `copyWith`/`merge`, and theme propagation.
- Expand existing widget tests (`manual_steps_test.dart`, `progress_steps_test.dart`, `stepper_steps_test.dart`, `timeline_steps_test.dart`) to test custom builders and style overrides.
- Run `flutter analyze` (0 issues) and `flutter test` (all passing).
