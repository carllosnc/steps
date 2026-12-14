import 'package:flutter/material.dart';

import '../core/step_item.dart';
import '../core/steps_controller.dart';

/// A compact, progress-bar driven step flow for forms, quizzes and surveys.
///
/// The header shows a progress bar (segmented or continuous), an optional
/// "Step X of Y" counter and the current step's title and subtitle. Below the
/// header the current [StepItem.content] is rendered, followed by the back and
/// next controls.
///
/// ```dart
/// ProgressSteps(
///   steps: const [
///     StepItem(
///       title: 'Account',
///       subtitle: 'Pick a username',
///       content: Text('Account form'),
///     ),
///     StepItem(
///       title: 'Confirm',
///       subtitle: 'Review your data',
///       content: Text('Summary'),
///     ),
///   ],
///   onCompleted: () => print('done'),
/// )
/// ```
class ProgressSteps extends StatefulWidget {
  /// Creates a progress based step flow.
  ///
  /// [steps] must contain at least one item and [initialStep] must be a valid
  /// index into [steps].
  const ProgressSteps({
    super.key,
    required this.steps,
    this.controller,
    this.initialStep = 0,
    this.onStepChanged,
    this.onCompleted,
    this.segmented = true,
    this.showStepCounter = true,
    this.activeColor,
    this.inactiveColor,
    this.nextLabel = 'Next',
    this.previousLabel = 'Back',
    this.finishLabel = 'Finish',
    this.headerBuilder,
    this.controlsBuilder,
  }) : assert(initialStep >= 0, 'initialStep must not be negative.');

  /// The steps displayed by the widget.
  final List<StepItem> steps;

  /// Optional controller keeping the current step in external state.
  ///
  /// When omitted an internal controller is created and disposed by the widget.
  final StepsController? controller;

  /// Step shown when the widget is first built.
  ///
  /// Ignored when [controller] is provided, in which case the controller's
  /// `currentStep` is used.
  final int initialStep;

  /// Called with the new step index whenever the current step changes.
  final ValueChanged<int>? onStepChanged;

  /// Called when the finish button is pressed on the last step.
  final VoidCallback? onCompleted;

  /// Whether the progress bar is split into one segment per step.
  ///
  /// When `false` a single continuous progress bar is shown instead.
  final bool segmented;

  /// Whether the "Step X of Y" counter is displayed.
  final bool showStepCounter;

  /// Color of the completed progress segments or of the progress bar value.
  final Color? activeColor;

  /// Color of the remaining progress segments or of the progress bar track.
  final Color? inactiveColor;

  /// Label of the button that advances to the next step.
  final String nextLabel;

  /// Label of the button that goes back to the previous step.
  final String previousLabel;

  /// Label of the button shown on the last step.
  final String finishLabel;

  /// Replaces the default header (progress bar, counter, title and subtitle).
  final Widget Function(
    BuildContext context,
    int currentStep,
    int totalSteps,
  )?
  headerBuilder;

  /// Replaces the default back and next controls.
  final Widget Function(BuildContext context, StepsController controller)?
  controlsBuilder;

  @override
  State<ProgressSteps> createState() => _ProgressStepsState();
}

class _ProgressStepsState extends State<ProgressSteps> {
  StepsController? _internalController;
  StepsController? _boundController;

  late int _lastStep;

  StepsController get _controller => widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.steps.isEmpty) {
      throw StateError('ProgressSteps requires at least one step.');
    }
    assert(
      widget.initialStep < widget.steps.length,
      'initialStep must be a valid index into steps.',
    );
    _bindController();
  }

  @override
  void didUpdateWidget(covariant ProgressSteps oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.controller, widget.controller)) {
      _unbindController();
      _bindController();
      return;
    }

    final externalController = widget.controller;
    if (externalController != null) {
      if (externalController.totalSteps != widget.steps.length) {
        externalController.setTotalSteps(widget.steps.length);
      }
    } else if (oldWidget.steps.length != widget.steps.length) {
      _internalController?.setTotalSteps(widget.steps.length);
    }
  }

  @override
  void dispose() {
    _unbindController();
    super.dispose();
  }

  void _bindController() {
    final externalController = widget.controller;
    if (externalController == null) {
      final initialStep = widget.initialStep < widget.steps.length
          ? widget.initialStep
          : 0;
      _internalController = StepsController(
        initialStep: initialStep,
        totalSteps: widget.steps.length,
      );
    } else if (externalController.totalSteps != widget.steps.length) {
      externalController.setTotalSteps(widget.steps.length);
    }
    _lastStep = _controller.currentStep;
    _boundController = _controller;
    _boundController!.addListener(_handleControllerChanged);
  }

  void _unbindController() {
    _boundController?.removeListener(_handleControllerChanged);
    _boundController = null;
    _internalController?.dispose();
    _internalController = null;
  }

  void _handleControllerChanged() {
    if (!mounted) {
      return;
    }
    final step = _controller.currentStep;
    if (step == _lastStep) {
      return;
    }
    _lastStep = step;
    setState(() {});
    widget.onStepChanged?.call(step);
  }

  void _finish() {
    widget.onCompleted?.call();
  }

  int get _safeStep {
    final step = _controller.currentStep;
    if (step < 0) {
      return 0;
    }
    if (step >= widget.steps.length) {
      return widget.steps.length - 1;
    }
    return step;
  }

  @override
  Widget build(BuildContext context) {
    final step = _safeStep;
    final item = widget.steps[step];
    final total = widget.steps.length;

    return Column(
      key: const Key('progress-steps'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.headerBuilder != null)
          widget.headerBuilder!(context, step, total)
        else
          _buildHeader(context, item, step, total),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: KeyedSubtree(
            key: const Key('progress-steps-content'),
            child: item.content ?? const SizedBox.shrink(),
          ),
        ),
        widget.controlsBuilder?.call(context, _controller) ??
            _buildControls(context, step, total),
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    StepItem item,
    int step,
    int total,
  ) {
    final theme = Theme.of(context);
    final activeColor = widget.activeColor ?? theme.colorScheme.primary;
    final inactiveColor =
        widget.inactiveColor ?? theme.colorScheme.surfaceContainerHighest;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.segmented)
          Row(
            key: const Key('progress-steps-segmented'),
            children: [
              for (var index = 0; index < total; index++) ...[
                if (index > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    key: Key('progress-steps-segment-$index'),
                    height: 6,
                    decoration: BoxDecoration(
                      color: index <= step ? activeColor : inactiveColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          )
        else
          ClipRRect(
            key: const Key('progress-steps-continuous'),
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (step + 1) / total,
              minHeight: 6,
              color: activeColor,
              backgroundColor: inactiveColor,
            ),
          ),
        if (widget.showStepCounter)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Step ${step + 1} of $total',
              key: const Key('progress-steps-counter'),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (item.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              item.title,
              key: const Key('progress-steps-title'),
              style: theme.textTheme.titleLarge,
            ),
          ),
        if (item.subtitle != null && item.subtitle!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              item.subtitle!,
              key: const Key('progress-steps-subtitle'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, int step, int total) {
    final isLast = step == total - 1;

    return Row(
      children: [
        OutlinedButton(
          key: const Key('progress-steps-back'),
          onPressed: _controller.canGoPrevious ? _controller.previous : null,
          child: Text(widget.previousLabel),
        ),
        const Spacer(),
        FilledButton(
          key: const Key('progress-steps-next'),
          onPressed: isLast ? _finish : _controller.next,
          child: Text(isLast ? widget.finishLabel : widget.nextLabel),
        ),
      ],
    );
  }
}
