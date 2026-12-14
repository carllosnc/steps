# Steps

[![Steps](https://github.com/carllosnc/steps/actions/workflows/dart.yml/badge.svg)](https://github.com/carllosnc/steps/actions/workflows/dart.yml)

A collection of ready-to-use step widgets for Flutter: onboarding pages,
progress based forms, horizontal and vertical steppers, and status timelines.
Every variation shares the same small data model, so you can move between
layouts without rewriting your step data.

<img src="steps-example.gif" width="200">

## Installation

```yaml
dependencies:
  steps: ^1.0.0
```

```dart
import 'package:steps/steps.dart';
```

## Widgets

| Widget | Best for |
| --- | --- |
| `ManualSteps` | Full screen, swipeable onboarding and welcome flows |
| `ProgressSteps` | Compact forms, quizzes and surveys driven by a progress bar |
| `StepperSteps` | Checkout, account setup and wizards, horizontal or vertical |
| `TimelineSteps` | Order tracking, checklists, process logs and statuses |

All widgets can be styled with your `ThemeData` and, where navigation is
supported, share the same `StepsController`, `StepItem` and `StepStatus` types.

## Shared model

```dart
enum StepStatus { pending, active, completed, error, disabled }

const step = StepItem(
  title: 'Shipping address',
  subtitle: 'Where should we deliver?',
  content: Text('Address form'),
  status: StepStatus.active,
  timestamp: '09:24', // used by TimelineSteps
);
```

`StepsController` owns the current step and can be shared with your own state:

```dart
final controller = StepsController(totalSteps: 3);

controller.next();     // 0 -> 1
controller.previous(); // 1 -> 0
controller.jumpTo(2);  // 0 -> 2

controller.currentStep;   // 2
controller.canGoNext;     // false
controller.isLastStep;    // true
```

Widgets that accept a `controller` keep it in sync with their content and never
dispose it. If you omit it, the widget creates and disposes its own controller.

## Customization & Theming

Every widget resolves its visual configuration from highest to lowest priority:

1. Explicit widget parameters, such as `activeColor` or `nodeSize`.
2. The widget's own `theme` parameter.
3. The closest ancestor `StepsTheme`.
4. Defaults from the ambient Material `ThemeData`.

Use `StepsTheme` to style a whole subtree, or pass `theme` to a single widget:

```dart
StepsTheme(
  data: const StepsThemeData(
    activeColor: Colors.indigo,
    completedColor: Colors.teal,
    connectorColor: Color(0xFFCBD5E1),
    padding: EdgeInsets.all(16),
    nodeSize: 28,
    lineWidth: 3,
    borderRadius: BorderRadius.all(Radius.circular(8)),
    titleStyle: TextStyle(fontWeight: FontWeight.w700),
  ),
  child: StepperSteps(steps: steps),
)
```

`StepsThemeData` is immutable and can be combined with `copyWith` and `merge`.
All fields are optional, and every widget accepts a `theme` parameter that
overrides the inherited `StepsTheme`:

```dart
TimelineSteps(
  theme: const StepsThemeData(activeColor: Colors.orange),
  steps: steps,
)
```

### Builders

For full control, each widget exposes granular builders:

| Widget | Builders |
| --- | --- |
| `ManualSteps` | `dotBuilder`, `controlsBuilder`, `pageBuilder` |
| `ProgressSteps` | `headerBuilder`, `progressBuilder`, `contentBuilder`, `controlsBuilder` |
| `StepperSteps` | `nodeBuilder`, `connectorBuilder`, `labelBuilder`, `contentBuilder`, `controlsBuilder` |
| `TimelineSteps` | `nodeBuilder`, `connectorBuilder`, `itemBuilder`, `contentBuilder`, `timestampBuilder` |

```dart
StepperSteps(
  steps: steps,
  nodeBuilder: (context, step, index, status) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: status == StepStatus.completed
          ? Colors.teal
          : Colors.grey.shade300,
      child: Text('${index + 1}'),
    );
  },
  controlsBuilder: (context, controller, onContinue, onPrevious, isLast) {
    return Row(
      children: [
        TextButton(onPressed: onPrevious, child: const Text('Back')),
        const Spacer(),
        FilledButton(
          onPressed: onContinue,
          child: Text(isLast ? 'Done' : 'Continue'),
        ),
      ],
    );
  },
)
```

The `example/` app applies `StepsTheme` to its progress and timeline demos and
shows custom button and page builders.

## ManualSteps

A full screen `PageView` onboarding flow with indicator dots, previous/next
controls, an optional skip button and an exit button on the last page.

```dart
ManualSteps(
  onExit: () => Navigator.pop(context),
  onSkip: () => Navigator.pop(context),
  screens: const [
    ManualScreen(
      backgroundColor: Colors.red,
      content: Text('Welcome'),
    ),
    ManualScreen(
      backgroundColor: Colors.deepPurple,
      content: Text('All set'),
    ),
  ],
)
```

Supported options:

- `screens` (at least two), `backgroundColor`, `buttonStyle`
- `dotColor`, `selectedDotColor`, `allowDotTap`
- `dotSize`, `activeDotSize`, `dotSpacing`, `physics`
- `nextIcon`, `previousIcon`
- `initialPage`, `onPageChanged`, `onSkip`, `skipText`
- `onExit`, `exitText`
- `theme`, `dotBuilder`, `controlsBuilder`, `pageBuilder`
- `controller` for external navigation

## ProgressSteps

A compact flow for forms, quizzes and surveys. The header contains a segmented
or continuous progress bar, an optional step counter and the current step's
title and subtitle.

```dart
final controller = StepsController(totalSteps: 3);

ProgressSteps(
  controller: controller,
  steps: const [
    StepItem(
      title: 'Your account',
      subtitle: 'Start with the basics',
      content: TextField(
        decoration: InputDecoration(labelText: 'Full name'),
      ),
    ),
    StepItem(
      title: 'Plan',
      subtitle: 'Choose a subscription',
      content: Text('Plan picker'),
    ),
    StepItem(
      title: 'Review',
      subtitle: 'Everything look right?',
      content: Text('Summary'),
    ),
  ],
  onStepChanged: (step) => debugPrint('Step $step'),
  onCompleted: () => debugPrint('Done'),
  segmented: true,
  showStepCounter: true,
  activeColor: Colors.indigo,
  inactiveColor: Colors.indigo.shade100,
  nextLabel: 'Next',
  previousLabel: 'Back',
  finishLabel: 'Finish',
);
```

Use `headerBuilder` or `controlsBuilder` to replace the default header or the
back/next controls with your own widgets. `progressBuilder` replaces only the
progress bar, while `contentBuilder` replaces the current step's content.

Additional options: `theme`, `padding`, `progressBarHeight`,
`progressBarRadius` and `contentBuilder`.

## StepperSteps

A classic wizard with numbered or custom icons connected by lines. Both layout
directions respect `StepStatus` and support validation through `canContinue`.

```dart
StepperSteps(
  direction: Axis.horizontal, // or Axis.vertical
  steps: const [
    StepItem(
      title: 'Account',
      subtitle: 'Create your account',
      content: Text('Account form'),
    ),
    StepItem(
      title: 'Profile',
      content: Text('Profile form'),
    ),
    StepItem(
      title: 'Review',
      content: Text('Review form'),
    ),
  ],
  canContinue: (currentStep) => true,
  onStepTapped: (step) => debugPrint('Tapped $step'),
  onCompleted: () => debugPrint('Done'),
  allowStepTapping: true,
  activeColor: Colors.indigo,
  completedColor: Colors.green,
  errorColor: Colors.red,
  nextLabel: 'Continue',
  previousLabel: 'Back',
  finishLabel: 'Done',
);
```

In `Axis.horizontal` the step header sits at the top and the active step's
content is rendered below it. In `Axis.vertical` every step header is listed and
the active step's content and controls are expanded inline.

Additional options: `theme`, `padding`, `nodeSize`, `lineWidth`,
`pendingColor`, `nodeBuilder`, `connectorBuilder`, `labelBuilder`,
`contentBuilder` and `controlsBuilder`.

## TimelineSteps

A vertical status timeline with connector lines, timestamps and optional
content, ideal for order tracking, checklists and process logs.

```dart
TimelineSteps(
  onStepTapped: (step) => debugPrint('Tapped $step'),
  steps: const [
    StepItem(
      title: 'Order placed',
      subtitle: 'We received your order',
      timestamp: '09:24',
      status: StepStatus.completed,
    ),
    StepItem(
      title: 'Out for delivery',
      timestamp: '11:02',
      status: StepStatus.active,
      content: Text('Driver is 10 minutes away'),
    ),
    StepItem(
      title: 'Delivered',
      timestamp: '13:40',
      status: StepStatus.pending,
    ),
  ],
);
```

Set `shrinkWrap` and `physics` when the timeline is placed inside another
scroll view. Use `theme`, `padding`, `connectorColor`, `nodeBuilder`,
`connectorBuilder`, `itemBuilder`, `contentBuilder` and `timestampBuilder` for
further customization.

## Example

The `example/` directory contains a gallery app with a demo for every widget:

```bash
cd example
flutter run
```

## Migration from 0.0.1

The `ManualSteps` and `ManualScreen` APIs are backward compatible: existing
`ManualSteps(screens: [...], onExit: ...)` code keeps working. The `0.0.1`
release threw an exception when fewer than two screens were provided; the widget
now validates this when it is mounted and reports a `StateError`. The active and
inactive dot colors were also swapped in `0.0.1` and are now applied correctly
(`selectedDotColor` for the active dot, `dotColor` for the others).

## License

See [LICENSE](LICENSE).

---

Carlos Costa
