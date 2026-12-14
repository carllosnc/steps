import 'package:flutter/material.dart';

import '../core/step_item.dart';
import '../core/steps_controller.dart';

/// A classic multi-step flow with numbered nodes connected by lines.
///
/// Use [StepperSteps] for checkout flows, account setup and wizards. The
/// widget supports both a horizontal header with a single content area and a
/// vertical list with the active step expanded inline.
///
/// ```dart
/// StepperSteps(
///   direction: Axis.vertical,
///   steps: const [
///     StepItem(title: 'Account', content: Text('Create your account')),
///     StepItem(title: 'Profile', content: Text('Tell us about you')),
///     StepItem(title: 'Review', content: Text('Confirm the details')),
///   ],
///   onCompleted: () => print('done'),
/// )
/// ```
class StepperSteps extends StatefulWidget {
  /// Creates a multi-step flow.
  ///
  /// [steps] must contain at least one item and [initialStep] must be a valid
  /// index into [steps].
  const StepperSteps({
    super.key,
    required this.steps,
    this.direction = Axis.horizontal,
    this.controller,
    this.initialStep = 0,
    this.onStepTapped,
    this.canContinue,
    this.onCompleted,
    this.allowStepTapping = true,
    this.activeColor,
    this.completedColor,
    this.errorColor,
    this.nextLabel = 'Continue',
    this.previousLabel = 'Back',
    this.finishLabel = 'Done',
  }) : assert(initialStep >= 0, 'initialStep must not be negative.');

  /// The steps displayed by the widget.
  final List<StepItem> steps;

  /// The direction of the step flow.
  ///
  /// [Axis.horizontal] renders a header bar with the active step's content
  /// below it. [Axis.vertical] renders every step in a list and expands the
  /// active step's content inline.
  final Axis direction;

  /// Optional controller keeping the current step in external state.
  ///
  /// When omitted an internal controller is created and disposed by the widget.
  final StepsController? controller;

  /// Step shown when the widget is first built.
  ///
  /// Ignored when [controller] is provided, in which case the controller's
  /// `currentStep` is used.
  final int initialStep;

  /// Called with the index of a step after it has been tapped.
  final ValueChanged<int>? onStepTapped;

  /// Optional validation hook called before advancing to the next step.
  ///
  /// Return `false` to keep the current step visible. The hook receives the
  /// index of the current step.
  final bool Function(int currentStep)? canContinue;

  /// Called when the finish button is pressed on the last step.
  final VoidCallback? onCompleted;

  /// Whether tapping a step moves to it.
  ///
  /// Steps with [StepStatus.disabled] can never be tapped.
  final bool allowStepTapping;

  /// Color of the active step node.
  final Color? activeColor;

  /// Color of completed step nodes and connectors.
  final Color? completedColor;

  /// Color of step nodes with [StepStatus.error].
  final Color? errorColor;

  /// Label of the button that advances to the next step.
  final String nextLabel;

  /// Label of the button that goes back to the previous step.
  final String previousLabel;

  /// Label of the button shown on the last step.
  final String finishLabel;

  @override
  State<StepperSteps> createState() => _StepperStepsState();
}

class _StepperStepsState extends State<StepperSteps> {
  static const double _nodeSize = 32;

  StepsController? _internalController;
  StepsController? _boundController;

  StepsController get _controller => widget.controller ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.steps.isEmpty) {
      throw StateError('StepperSteps requires at least one step.');
    }
    assert(
      widget.initialStep < widget.steps.length,
      'initialStep must be a valid index into steps.',
    );
    _bindController();
  }

  @override
  void didUpdateWidget(covariant StepperSteps oldWidget) {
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
    if (mounted) {
      setState(() {});
    }
  }

  bool get _canContinueFromCurrent =>
      widget.canContinue?.call(_controller.currentStep) ?? true;

  bool _canTap(int index) {
    if (!widget.allowStepTapping || index == _controller.currentStep) {
      return false;
    }
    if (_statusFor(index) == StepStatus.disabled) {
      return false;
    }
    if (index > _controller.currentStep && !_canContinueFromCurrent) {
      return false;
    }
    return true;
  }

  void _handleStepTap(int index) {
    if (!_canTap(index)) {
      return;
    }
    widget.onStepTapped?.call(index);
    _controller.jumpTo(index);
  }

  void _handleNext() {
    if (!_canContinueFromCurrent) {
      return;
    }
    if (_controller.isLastStep) {
      widget.onCompleted?.call();
      return;
    }
    _controller.next();
  }

  StepStatus _statusFor(int index) {
    final explicitStatus = widget.steps[index].status;
    switch (explicitStatus) {
      case StepStatus.completed:
      case StepStatus.error:
      case StepStatus.disabled:
        return explicitStatus;
      case StepStatus.pending:
      case StepStatus.active:
        break;
    }

    final currentStep = _controller.currentStep;
    if (index < currentStep) {
      return StepStatus.completed;
    }
    if (index == currentStep) {
      return StepStatus.active;
    }
    return StepStatus.pending;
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

  Color _activeColor(BuildContext context) =>
      widget.activeColor ?? Theme.of(context).colorScheme.primary;

  Color _completedColor(BuildContext context) =>
      widget.completedColor ?? Colors.green;

  Color _errorColor(BuildContext context) =>
      widget.errorColor ?? Theme.of(context).colorScheme.error;

  Color _connectorColor(BuildContext context, StepStatus status) {
    if (status == StepStatus.completed) {
      return _completedColor(context);
    }
    return Theme.of(context).colorScheme.outlineVariant;
  }

  @override
  Widget build(BuildContext context) {
    return widget.direction == Axis.vertical
        ? _buildVertical(context)
        : _buildHorizontal(context);
  }

  Widget _buildHorizontal(BuildContext context) {
    final step = _safeStep;
    final content = widget.steps[step].content;

    return Column(
      key: const Key('stepper-steps-horizontal'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < widget.steps.length; index++) ...[
                if (index > 0)
                  Container(
                    key: Key('stepper-steps-connector-${index - 1}'),
                    width: 32,
                    height: 2,
                    margin: const EdgeInsets.only(top: _nodeSize / 2 + 7),
                    color: _connectorColor(context, _statusFor(index - 1)),
                  ),
                _buildHorizontalStep(context, index),
              ],
            ],
          ),
        ),
        if (content != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: KeyedSubtree(
              key: const Key('stepper-steps-content'),
              child: content,
            ),
          )
        else
          const SizedBox.shrink(),
        _buildControls(context),
      ],
    );
  }

  Widget _buildHorizontalStep(BuildContext context, int index) {
    final theme = Theme.of(context);
    final status = _statusFor(index);
    final isActive = index == _safeStep;

    return InkWell(
      key: Key('stepper-steps-step-$index'),
      onTap: _canTap(index) ? () => _handleStepTap(index) : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNode(context, index, status),
            const SizedBox(height: 6),
            SizedBox(
              width: 88,
              child: Text(
                widget.steps[index].title,
                key: Key('stepper-steps-title-$index'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: status == StepStatus.disabled
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                      : isActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVertical(BuildContext context) {
    return Column(
      key: const Key('stepper-steps-vertical'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.steps.length; index++)
          _buildVerticalStep(context, index),
      ],
    );
  }

  Widget _buildVerticalStep(BuildContext context, int index) {
    final theme = Theme.of(context);
    final step = _safeStep;
    final status = _statusFor(index);
    final item = widget.steps[index];
    final isActive = index == step;
    final isLast = index == widget.steps.length - 1;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _nodeSize,
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _canTap(index)
                      ? () => _handleStepTap(index)
                      : null,
                  child: _buildNode(context, index, status),
                ),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(
                        key: Key('stepper-steps-connector-$index'),
                        width: 2,
                        color: _connectorColor(context, status),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  key: Key('stepper-steps-step-$index'),
                  onTap: _canTap(index)
                      ? () => _handleStepTap(index)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          key: Key('stepper-steps-title-$index'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: status == StepStatus.disabled
                                ? theme.colorScheme.onSurface.withValues(
                                    alpha: 0.38,
                                  )
                                : isActive
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                            fontWeight: isActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        if (item.subtitle != null &&
                            item.subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle!,
                            key: Key('stepper-steps-subtitle-$index'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (isActive) ...[
                  if (item.content != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: KeyedSubtree(
                        key: Key('stepper-steps-content-$index'),
                        child: item.content!,
                      ),
                    ),
                  _buildControls(context),
                ],
                if (!isLast) const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNode(BuildContext context, int index, StepStatus status) {
    final theme = Theme.of(context);

    final Color background;
    final Color border;
    final Color foreground;

    switch (status) {
      case StepStatus.completed:
        background = _completedColor(context);
        border = _completedColor(context);
        foreground = Colors.white;
      case StepStatus.active:
        background = _activeColor(context);
        border = _activeColor(context);
        foreground = theme.colorScheme.onPrimary;
      case StepStatus.error:
        background = _errorColor(context);
        border = _errorColor(context);
        foreground = theme.colorScheme.onError;
      case StepStatus.disabled:
        background = theme.colorScheme.onSurface.withValues(alpha: 0.08);
        border = Colors.transparent;
        foreground = theme.colorScheme.onSurface.withValues(alpha: 0.38);
      case StepStatus.pending:
        background = theme.colorScheme.surface;
        border = theme.colorScheme.outlineVariant;
        foreground = theme.colorScheme.onSurfaceVariant;
    }

    final Widget child;
    final customIcon = widget.steps[index].icon;
    if (customIcon != null) {
      child = customIcon;
    } else {
      switch (status) {
        case StepStatus.completed:
          child = Icon(Icons.check, size: 18, color: foreground);
        case StepStatus.error:
          child = Icon(Icons.close, size: 18, color: foreground);
        case StepStatus.active:
        case StepStatus.pending:
        case StepStatus.disabled:
          child = Text(
            '${index + 1}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          );
      }
    }

    return Container(
      key: Key('stepper-steps-node-$index'),
      width: _nodeSize,
      height: _nodeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
      child: IconTheme(
        data: IconThemeData(color: foreground, size: 18),
        child: child,
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    final isLast = _safeStep == widget.steps.length - 1;

    return Row(
      children: [
        OutlinedButton(
          key: const Key('stepper-steps-back'),
          onPressed: _controller.canGoPrevious ? _controller.previous : null,
          child: Text(widget.previousLabel),
        ),
        const Spacer(),
        FilledButton(
          key: const Key('stepper-steps-next'),
          onPressed: _handleNext,
          child: Text(isLast ? widget.finishLabel : widget.nextLabel),
        ),
      ],
    );
  }
}
