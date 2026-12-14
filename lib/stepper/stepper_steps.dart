import 'package:flutter/material.dart';

import '../core/step_item.dart';
import '../core/steps_controller.dart';
import '../core/steps_theme.dart';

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
    this.theme,
    this.padding,
    this.nodeSize,
    this.lineWidth,
    this.pendingColor,
    this.nodeBuilder,
    this.connectorBuilder,
    this.labelBuilder,
    this.contentBuilder,
    this.controlsBuilder,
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

  /// Theme applied to this widget.
  ///
  /// Overrides a [StepsTheme] ancestor but is overridden by explicit widget
  /// parameters such as [activeColor] and [nodeSize].
  final StepsThemeData? theme;

  /// Padding applied around the whole step flow.
  ///
  /// Overrides [StepsThemeData.padding].
  final EdgeInsetsGeometry? padding;

  /// Diameter of the step nodes.
  ///
  /// Overrides [StepsThemeData.nodeSize]. Defaults to `32`.
  final double? nodeSize;

  /// Thickness of the connector lines.
  ///
  /// Overrides [StepsThemeData.lineWidth]. Defaults to `2`.
  final double? lineWidth;

  /// Color of pending nodes and connectors.
  ///
  /// Overrides [StepsThemeData.pendingColor]. When no [connectorColor] is set
  /// in the theme this color is also used for pending connectors.
  final Color? pendingColor;

  /// Builds a custom node for a step.
  ///
  /// Receives the [StepItem], its [index] and the effective [StepStatus].
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
    StepStatus effectiveStatus,
  )? nodeBuilder;

  /// Builds a custom connector between two steps.
  ///
  /// [index] identifies the step before the connector, [isCompleted] reports
  /// whether that step is completed and [direction] is the layout direction.
  final Widget Function(
    BuildContext context,
    int index,
    bool isCompleted,
    Axis direction,
  )? connectorBuilder;

  /// Builds a custom title and subtitle for a step.
  ///
  /// Receives the [StepItem], its [index] and the effective [StepStatus].
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
    StepStatus effectiveStatus,
  )? labelBuilder;

  /// Builds the content of a step.
  ///
  /// Replaces the default [StepItem.content].
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
  )? contentBuilder;

  /// Replaces the default back and continue controls.
  ///
  /// [onContinue] performs validation and advances the flow. [onPrevious]
  /// never navigates before the first step. [isLastStep] reports whether the
  /// current step is the last one.
  final Widget Function(
    BuildContext context,
    StepsController controller,
    VoidCallback onContinue,
    VoidCallback onPrevious,
    bool isLastStep,
  )? controlsBuilder;

  @override
  State<StepperSteps> createState() => _StepperStepsState();
}

class _StepperStepsState extends State<StepperSteps> {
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
      final initialStep =
          widget.initialStep < widget.steps.length ? widget.initialStep : 0;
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

  /// Resolves the inherited theme with the widget theme taking precedence.
  StepsThemeData _resolveTheme(BuildContext context) {
    return const StepsThemeData()
        .merge(StepsTheme.maybeOf(context))
        .merge(widget.theme);
  }

  double _nodeSize(StepsThemeData theme) =>
      widget.nodeSize ?? theme.nodeSize ?? 32;

  double _lineWidth(StepsThemeData theme) =>
      widget.lineWidth ?? theme.lineWidth ?? 2;

  Color _activeColor(BuildContext context, StepsThemeData theme) =>
      widget.activeColor ??
      theme.activeColor ??
      Theme.of(context).colorScheme.primary;

  Color _completedColor(BuildContext context, StepsThemeData theme) =>
      widget.completedColor ?? theme.completedColor ?? Colors.green;

  Color _errorColor(BuildContext context, StepsThemeData theme) =>
      widget.errorColor ??
      theme.errorColor ??
      Theme.of(context).colorScheme.error;

  Color _pendingColor(BuildContext context, StepsThemeData theme) =>
      widget.pendingColor ??
      theme.pendingColor ??
      Theme.of(context).colorScheme.outlineVariant;

  Color _connectorColor(
    BuildContext context,
    StepsThemeData theme,
    StepStatus status,
  ) {
    if (status == StepStatus.completed) {
      return _completedColor(context, theme);
    }
    return widget.pendingColor ??
        theme.connectorColor ??
        theme.pendingColor ??
        Theme.of(context).colorScheme.outlineVariant;
  }

  @override
  Widget build(BuildContext context) {
    final theme = _resolveTheme(context);
    final padding = widget.padding ?? theme.padding ?? EdgeInsets.zero;

    return Padding(
      padding: padding,
      child: widget.direction == Axis.vertical
          ? _buildVertical(context, theme)
          : _buildHorizontal(context, theme),
    );
  }

  Widget _buildHorizontal(BuildContext context, StepsThemeData theme) {
    final step = _safeStep;
    final item = widget.steps[step];
    final hasContent = widget.contentBuilder != null || item.content != null;
    final nodeSize = _nodeSize(theme);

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
                if (index > 0) _buildConnector(context, theme, index - 1),
                _buildHorizontalStep(context, theme, nodeSize, index),
              ],
            ],
          ),
        ),
        if (hasContent)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: KeyedSubtree(
              key: const Key('stepper-steps-content'),
              child: widget.contentBuilder?.call(context, item, step) ??
                  item.content!,
            ),
          )
        else
          const SizedBox.shrink(),
        _buildControls(context, theme),
      ],
    );
  }

  Widget _buildConnector(
    BuildContext context,
    StepsThemeData theme,
    int index,
  ) {
    final isCompleted = _statusFor(index) == StepStatus.completed;

    if (widget.connectorBuilder != null) {
      return KeyedSubtree(
        key: Key('stepper-steps-connector-$index'),
        child: widget.connectorBuilder!(
          context,
          index,
          isCompleted,
          Axis.horizontal,
        ),
      );
    }

    return Container(
      key: Key('stepper-steps-connector-$index'),
      width: 32,
      height: _lineWidth(theme),
      margin: EdgeInsets.only(top: _nodeSize(theme) / 2 + 7),
      color: _connectorColor(context, theme, _statusFor(index)),
    );
  }

  Widget _buildHorizontalStep(
    BuildContext context,
    StepsThemeData theme,
    double nodeSize,
    int index,
  ) {
    final materialTheme = Theme.of(context);
    final status = _statusFor(index);
    final isActive = index == _safeStep;
    final item = widget.steps[index];

    return InkWell(
      key: Key('stepper-steps-step-$index'),
      onTap: _canTap(index) ? () => _handleStepTap(index) : null,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildNode(context, theme, nodeSize, index, status),
            const SizedBox(height: 6),
            if (widget.labelBuilder != null)
              widget.labelBuilder!(context, item, index, status)
            else
              SizedBox(
                width: 88,
                child: Text(
                  item.title,
                  key: Key('stepper-steps-title-$index'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style:
                      (theme.titleStyle ?? materialTheme.textTheme.labelMedium)
                          ?.copyWith(
                    color: status == StepStatus.disabled
                        ? materialTheme.colorScheme.onSurface.withValues(
                            alpha: 0.38,
                          )
                        : isActive
                            ? materialTheme.colorScheme.primary
                            : materialTheme.colorScheme.onSurface,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVertical(BuildContext context, StepsThemeData theme) {
    return Column(
      key: const Key('stepper-steps-vertical'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.steps.length; index++)
          _buildVerticalStep(context, theme, index),
      ],
    );
  }

  Widget _buildVerticalStep(
    BuildContext context,
    StepsThemeData theme,
    int index,
  ) {
    final materialTheme = Theme.of(context);
    final step = _safeStep;
    final status = _statusFor(index);
    final item = widget.steps[index];
    final isActive = index == step;
    final isLast = index == widget.steps.length - 1;
    final nodeSize = _nodeSize(theme);
    final hasContent = widget.contentBuilder != null || item.content != null;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: nodeSize,
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _canTap(index) ? () => _handleStepTap(index) : null,
                  child: _buildNode(context, theme, nodeSize, index, status),
                ),
                if (!isLast) _buildVerticalConnector(context, theme, index),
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
                  onTap: _canTap(index) ? () => _handleStepTap(index) : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: widget.labelBuilder != null
                        ? widget.labelBuilder!(context, item, index, status)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                key: Key('stepper-steps-title-$index'),
                                style: (theme.titleStyle ??
                                        materialTheme.textTheme.titleMedium)
                                    ?.copyWith(
                                  color: status == StepStatus.disabled
                                      ? materialTheme.colorScheme.onSurface
                                          .withValues(alpha: 0.38)
                                      : isActive
                                          ? materialTheme.colorScheme.primary
                                          : materialTheme.colorScheme.onSurface,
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
                                  style: (theme.subtitleStyle ??
                                          materialTheme.textTheme.bodySmall)
                                      ?.copyWith(
                                    color: materialTheme
                                        .colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
                if (isActive) ...[
                  if (hasContent)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: KeyedSubtree(
                        key: Key('stepper-steps-content-$index'),
                        child:
                            widget.contentBuilder?.call(context, item, index) ??
                                item.content!,
                      ),
                    ),
                  _buildControls(context, theme),
                ],
                if (!isLast) const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalConnector(
    BuildContext context,
    StepsThemeData theme,
    int index,
  ) {
    final isCompleted = _statusFor(index) == StepStatus.completed;

    return Expanded(
      child: Center(
        child: widget.connectorBuilder != null
            ? KeyedSubtree(
                key: Key('stepper-steps-connector-$index'),
                child: widget.connectorBuilder!(
                  context,
                  index,
                  isCompleted,
                  Axis.vertical,
                ),
              )
            : Container(
                key: Key('stepper-steps-connector-$index'),
                width: _lineWidth(theme),
                color: _connectorColor(context, theme, _statusFor(index)),
              ),
      ),
    );
  }

  Widget _buildNode(
    BuildContext context,
    StepsThemeData theme,
    double nodeSize,
    int index,
    StepStatus status,
  ) {
    final materialTheme = Theme.of(context);

    if (widget.nodeBuilder != null) {
      return KeyedSubtree(
        key: Key('stepper-steps-node-$index'),
        child: widget.nodeBuilder!(
          context,
          widget.steps[index],
          index,
          status,
        ),
      );
    }

    final Color background;
    final Color border;
    final Color foreground;

    switch (status) {
      case StepStatus.completed:
        background = _completedColor(context, theme);
        border = _completedColor(context, theme);
        foreground = Colors.white;
      case StepStatus.active:
        background = _activeColor(context, theme);
        border = _activeColor(context, theme);
        foreground = materialTheme.colorScheme.onPrimary;
      case StepStatus.error:
        background = _errorColor(context, theme);
        border = _errorColor(context, theme);
        foreground = materialTheme.colorScheme.onError;
      case StepStatus.disabled:
        background = theme.disabledColor?.withValues(alpha: 0.12) ??
            materialTheme.colorScheme.onSurface.withValues(alpha: 0.08);
        border = Colors.transparent;
        foreground = theme.disabledColor ??
            materialTheme.colorScheme.onSurface.withValues(alpha: 0.38);
      case StepStatus.pending:
        background = materialTheme.colorScheme.surface;
        border = _pendingColor(context, theme);
        foreground = widget.pendingColor ??
            theme.pendingColor ??
            materialTheme.colorScheme.onSurfaceVariant;
    }

    final Widget child;
    final customIcon = widget.steps[index].icon;
    if (customIcon != null) {
      child = customIcon;
    } else {
      switch (status) {
        case StepStatus.completed:
          child = Icon(Icons.check, size: nodeSize * 0.56, color: foreground);
        case StepStatus.error:
          child = Icon(Icons.close, size: nodeSize * 0.56, color: foreground);
        case StepStatus.active:
        case StepStatus.pending:
        case StepStatus.disabled:
          child = Text(
            '${index + 1}',
            style: materialTheme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          );
      }
    }

    return Container(
      key: Key('stepper-steps-node-$index'),
      width: nodeSize,
      height: nodeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
      child: IconTheme(
        data: IconThemeData(color: foreground, size: nodeSize * 0.56),
        child: child,
      ),
    );
  }

  Widget _buildControls(BuildContext context, StepsThemeData theme) {
    final isLast = _safeStep == widget.steps.length - 1;

    if (widget.controlsBuilder != null) {
      return widget.controlsBuilder!(
        context,
        _controller,
        _handleNext,
        _controller.previous,
        isLast,
      );
    }

    return Row(
      children: [
        OutlinedButton(
          key: const Key('stepper-steps-back'),
          style: theme.secondaryButtonStyle,
          onPressed: _controller.canGoPrevious ? _controller.previous : null,
          child: Text(widget.previousLabel),
        ),
        const Spacer(),
        FilledButton(
          key: const Key('stepper-steps-next'),
          style: theme.primaryButtonStyle,
          onPressed: _handleNext,
          child: Text(isLast ? widget.finishLabel : widget.nextLabel),
        ),
      ],
    );
  }
}
