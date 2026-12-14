# Steps v1.0 Implementation Plan

Goal: Upgrade `steps` from a single onboarding widget (`ManualSteps`) into a general-purpose, well-tested Flutter steps component library (`1.0.0`) with multiple step variations.

## 1. Shared Core (`lib/core/`)

### `lib/core/steps_controller.dart`
- `class StepsController extends ChangeNotifier`
- Constructor: `StepsController({int initialStep = 0, required int totalSteps})` (assert `totalSteps >= 1`, `initialStep >= 0 && initialStep < totalSteps`).
- Getters:
  - `int get currentStep`
  - `int get totalSteps`
  - `bool get canGoNext => _currentStep < totalSteps - 1`
  - `bool get canGoPrevious => _currentStep > 0`
  - `bool get isFirstStep => _currentStep == 0`
  - `bool get isLastStep => _currentStep == totalSteps - 1`
- Methods:
  - `void next()` — advances if `canGoNext`, notifies listeners.
  - `void previous()` — goes back if `canGoPrevious`, notifies listeners.
  - `void jumpTo(int step)` — validates `0 <= step < totalSteps`, updates `_currentStep`, notifies listeners.
  - `void setTotalSteps(int total)` — clamps `_currentStep` if needed.

### `lib/core/step_item.dart`
- `enum StepStatus { pending, active, completed, error, disabled }`
- `class StepItem` (immutable data class):
  - `final String title;`
  - `final String? subtitle;`
  - `final Widget? content;`
  - `final Widget? icon;`
  - `final StepStatus status;`
  - `final String? timestamp;` (useful for `TimelineSteps`)

## 2. Component Variations (`lib/`)

### 2.1 `ManualSteps` & `ManualScreen` (`lib/manual/manual_steps.dart`, `lib/manual/manual_screen.dart`)
Keep existing onboarding/welcome API backward-compatible while fixing bugs and adding polish:
- **Bug fixes**:
  - Fix inverted dot colors: active dot (`_currentPage == index`) must use `getSelectedDotColor()`, inactive dots must use `getDotColor()`.
  - Dispose `_controller` (`PageController`) in `dispose()`.
  - Guard `_controller?.page` against `null` inside the `PageController` listener (`final page = _controller?.page; if (page != null) ...`).
  - Disable the previous button on page 0 (`onPressed: _currentPage == 0 ? null : ...`) in addition to visual opacity.
  - Replace `Positioned` (without bounds) around `manual-steps-items` with `Positioned.fill` and replace `MediaQuery.of(context).size.width` with `LayoutBuilder` so `ManualSteps` works inside non-fullscreen containers.
  - Validate `screens.length >= 2` in `initState()` / constructor `assert` rather than throwing inside `build()`.
- **Enhancements**:
  - Add `int initialPage` (default `0`).
  - Add `ValueChanged<int>? onPageChanged`.
  - Add `VoidCallback? onSkip` and `Widget? skipText` (or `Text skipText` / `String`).
  - Add `bool allowDotTap` (default `true`) to jump to a page when tapping a dot.
  - Add `StepsController? controller` optional integration.
  - Add `Semantics` labels for Previous, Next, Exit, Skip, and step dots.
  - Add Dartdoc (`///`) comments to all public classes and fields.

### 2.2 `ProgressSteps` (`lib/progress/progress_steps.dart`)
Compact progress-bar-driven step flow for forms, quizzes, and surveys:
- Props:
  - `required List<StepItem> steps` (assert `steps.length >= 1`)
  - `StepsController? controller` (creates internal one if omitted)
  - `int initialStep = 0`
  - `ValueChanged<int>? onStepChanged`
  - `VoidCallback? onCompleted`
  - `bool segmented = true` (segmented bars vs continuous `LinearProgressIndicator`-style bar)
  - `bool showStepCounter = true` (e.g. `Step 2 of 5`)
  - `Color? activeColor`, `Color? inactiveColor`
  - `String nextLabel = 'Next'`, `String previousLabel = 'Back'`, `String finishLabel = 'Finish'`
  - `Widget Function(BuildContext, int currentStep, int totalSteps)? headerBuilder`
  - `Widget Function(BuildContext, StepsController controller)? controlsBuilder`
- Behavior:
  - Displays header (progress bar + optional counter + current `StepItem.title` / `subtitle`), current `StepItem.content`, and navigation controls.
  - Back button disabled on first step; Finish button calls `onCompleted` on last step.

### 2.3 `StepperSteps` (`lib/stepper/stepper_steps.dart`)
Classic multi-step flow (checkout, account setup, wizards) supporting horizontal and vertical layouts:
- Props:
  - `required List<StepItem> steps` (assert `steps.length >= 1`)
  - `Axis direction = Axis.horizontal`
  - `StepsController? controller`
  - `int initialStep = 0`
  - `ValueChanged<int>? onStepTapped`
  - `bool Function(int currentStep)? canContinue` (optional validation hook before advancing)
  - `VoidCallback? onCompleted`
  - `bool allowStepTapping = true`
  - `Color? activeColor`, `Color? completedColor`, `Color? errorColor`
  - `String nextLabel = 'Continue'`, `String previousLabel = 'Back'`, `String finishLabel = 'Done'`
- Behavior:
  - Renders numbered/icon step nodes connected by lines.
  - Respects `StepStatus` (`completed`, `active`, `error`, `disabled`, `pending`) for node styling and tap handling.
  - In `Axis.horizontal`, shows step header bar at top and active step's `content` below + controls.
  - In `Axis.vertical`, shows each step header with connector line and expands the active step's `content` + controls inline.

### 2.4 `TimelineSteps` (`lib/timeline/timeline_steps.dart`)
Vertical status/tracking steps (order tracking, checklists, process logs):
- Props:
  - `required List<StepItem> steps`
  - `ValueChanged<int>? onStepTapped`
  - `Color? activeColor`, `Color? completedColor`, `Color? errorColor`, `Color? pendingColor`
  - `double lineWidth = 2.0`
  - `double nodeSize = 24.0`
  - `bool shrinkWrap = false`
  - `ScrollPhysics? physics`
- Behavior:
  - Renders vertical timeline nodes with status icons (check for `completed`, error icon for `error`, filled/ring for `active`, muted dot for `pending`/`disabled`), vertical connector lines, `title`, optional `subtitle`, optional `timestamp`, and optional `content`.

## 3. Exports (`lib/steps.dart`)
Export all public files:
- `core/step_item.dart`
- `core/steps_controller.dart`
- `manual/manual_screen.dart`
- `manual/manual_steps.dart`
- `progress/progress_steps.dart`
- `stepper/stepper_steps.dart`
- `timeline/timeline_steps.dart`

## 4. Tests (`test/`)
- Update `test/manual_steps_test.dart`:
  - Initial render, `< 2` screens validation, next/previous navigation, disabled back button on page 0, `onExit` on last page, `onSkip`, `onPageChanged`, dot indicator colors (active vs inactive), dot tap navigation.
- Add `test/steps_controller_test.dart`:
  - Initial state, `next()`, `previous()`, `jumpTo()`, bounds clamping/assertions.
- Add `test/progress_steps_test.dart`:
  - Segmented vs continuous bar, `Step X of Y` counter, Back/Next/Finish, `onCompleted`, `onStepChanged`.
- Add `test/stepper_steps_test.dart`:
  - Horizontal and vertical layouts, `StepStatus` rendering (`completed`, `error`, `disabled`), `canContinue` blocking advance, `onStepTapped`, `onCompleted`.
- Add `test/timeline_steps_test.dart`:
  - Renders all statuses, timestamps, subtitles, `content`, and `onStepTapped`.

## 5. Example & Package Release Prep
- Update `example/` (`example/lib/main.dart`) with a clean demo gallery showcasing `ManualSteps`, `ProgressSteps`, `StepperSteps` (horizontal & vertical), and `TimelineSteps`.
- Update `pubspec.yaml` to `version: 1.0.0`, add `description` and `repository`/`homepage` if appropriate.
- Update `CHANGELOG.md` for `1.0.0`.
- Update `README.md` with documentation and usage examples for all 4 variations (remove under-construction banner).
- Run `flutter analyze`, `flutter test`, and `dart pub publish --dry-run` (all must pass with 0 issues).
