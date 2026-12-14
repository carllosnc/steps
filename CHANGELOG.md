## 1.0.0

First stable release. The package is no longer limited to onboarding pages: it
now ships four step variations built on a shared model.

### Added

- `StepsController` for reading and changing the current step, with
  `next()`, `previous()`, `jumpTo()` and `setTotalSteps()`.
- `StepItem` and `StepStatus` (`pending`, `active`, `completed`, `error`,
  `disabled`) as a shared, immutable step description.
- `ProgressSteps`: compact progress-bar driven flow with segmented or
  continuous bars, step counter, custom labels, header and controls builders.
- `StepperSteps`: horizontal and vertical multi-step wizards with numbered or
  custom icons, connector lines, status aware nodes, `canContinue` validation
  and `onStepTapped`.
- `TimelineSteps`: vertical status timeline with node/line sizing, custom
  colors, timestamps, subtitles, content and optional tapping.
- `ManualSteps` enhancements: `initialPage`, `onPageChanged`, `onSkip`,
  `skipText`, `allowDotTap` and optional `StepsController` integration.
- Accessibility semantics for the manual navigation buttons and step dots.
- Widget and unit tests for every widget and for `StepsController`.
- Example gallery covering all four variations.

### Fixed

- Active and inactive `ManualSteps` dot colors were inverted.
- The internal `PageController` was never disposed.
- The page scroll listener could read a `null` page.
- The previous button stayed enabled on the first page.
- `ManualSteps` no longer uses unbounded `Positioned` or `MediaQuery` width, so
  it works inside non-fullscreen containers.
- Fewer than two `ManualSteps` screens are now validated when the widget is
  mounted instead of throwing from `build()`.

### Changed

- `pubspec.yaml`, package metadata and documentation updated for `1.0.0`.

## 0.0.1

- Initial release with `ManualSteps` and `ManualScreen`.
