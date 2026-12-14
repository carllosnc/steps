import 'package:flutter/material.dart';

import '../core/step_item.dart';

/// A vertical timeline used to display statuses, checklists and process logs.
///
/// Every [StepItem] is rendered as a node on a vertical line together with its
/// title, optional subtitle, timestamp and content. The node appearance is
/// driven by [StepItem.status].
///
/// ```dart
/// TimelineSteps(
///   steps: const [
///     StepItem(
///       title: 'Order placed',
///       subtitle: 'We received your order',
///       timestamp: '09:24',
///       status: StepStatus.completed,
///     ),
///     StepItem(
///       title: 'On its way',
///       timestamp: '11:02',
///       status: StepStatus.active,
///       content: Text('Driver is 10 minutes away'),
///     ),
///   ],
/// )
/// ```
class TimelineSteps extends StatelessWidget {
  /// Creates a vertical timeline.
  const TimelineSteps({
    super.key,
    required this.steps,
    this.onStepTapped,
    this.activeColor,
    this.completedColor,
    this.errorColor,
    this.pendingColor,
    this.lineWidth = 2.0,
    this.nodeSize = 24.0,
    this.shrinkWrap = false,
    this.physics,
  });

  /// The steps rendered from top to bottom.
  final List<StepItem> steps;

  /// Called with the index of a step when it is tapped.
  ///
  /// When `null` the items are not tappable.
  final ValueChanged<int>? onStepTapped;

  /// Color of the active node.
  final Color? activeColor;

  /// Color of completed nodes and of the line below them.
  final Color? completedColor;

  /// Color of nodes with [StepStatus.error].
  final Color? errorColor;

  /// Color of the connector line and of pending nodes.
  final Color? pendingColor;

  /// Width of the vertical connector line.
  final double lineWidth;

  /// Diameter of the timeline nodes.
  final double nodeSize;

  /// Whether the internal [ListView] should shrink-wrap its content.
  ///
  /// Set this to `true` when the timeline is placed inside another scroll
  /// view. Defaults to `false`.
  final bool shrinkWrap;

  /// Scroll physics forwarded to the internal [ListView].
  final ScrollPhysics? physics;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      key: const Key('timeline-steps-list'),
      shrinkWrap: shrinkWrap,
      physics: physics,
      itemCount: steps.length,
      itemBuilder: (context, index) => _TimelineStep(
        step: steps[index],
        index: index,
        isLast: index == steps.length - 1,
        onTap: onStepTapped == null
            ? null
            : () => onStepTapped!(index),
        activeColor: activeColor,
        completedColor: completedColor,
        errorColor: errorColor,
        pendingColor: pendingColor,
        lineWidth: lineWidth,
        nodeSize: nodeSize,
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.step,
    required this.index,
    required this.isLast,
    required this.onTap,
    required this.activeColor,
    required this.completedColor,
    required this.errorColor,
    required this.pendingColor,
    required this.lineWidth,
    required this.nodeSize,
  });

  final StepItem step;
  final int index;
  final bool isLast;
  final VoidCallback? onTap;
  final Color? activeColor;
  final Color? completedColor;
  final Color? errorColor;
  final Color? pendingColor;
  final double lineWidth;
  final double nodeSize;

  Color _active(BuildContext context) =>
      activeColor ?? Theme.of(context).colorScheme.primary;

  Color _completed(BuildContext context) =>
      completedColor ?? Colors.green;

  Color _error(BuildContext context) =>
      errorColor ?? Theme.of(context).colorScheme.error;

  Color _pending(BuildContext context) =>
      pendingColor ?? Theme.of(context).colorScheme.outlineVariant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: nodeSize,
            child: Column(
              children: [
                _buildNode(context),
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: Container(
                        key: Key('timeline-steps-line-$index'),
                        width: lineWidth,
                        color: step.status == StepStatus.completed
                            ? _completed(context)
                            : _pending(context),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: nodeSize * 0.5),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                top: nodeSize * 0.1,
                bottom: isLast ? 0 : 24,
              ),
              child: InkWell(
                key: Key('timeline-steps-item-$index'),
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            step.title,
                            key: Key('timeline-steps-title-$index'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: step.status == StepStatus.disabled
                                  ? theme.colorScheme.onSurface.withValues(
                                      alpha: 0.38,
                                    )
                                  : theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (step.timestamp != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            step.timestamp!,
                            key: Key('timeline-steps-timestamp-$index'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (step.subtitle != null && step.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        step.subtitle!,
                        key: Key('timeline-steps-subtitle-$index'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (step.content != null) ...[
                      const SizedBox(height: 8),
                      KeyedSubtree(
                        key: Key('timeline-steps-content-$index'),
                        child: step.content!,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNode(BuildContext context) {
    final Color background;
    final Color border;
    final Color foreground;

    switch (step.status) {
      case StepStatus.completed:
        background = _completed(context);
        border = _completed(context);
        foreground = Colors.white;
      case StepStatus.active:
        background = Theme.of(context).colorScheme.surface;
        border = _active(context);
        foreground = _active(context);
      case StepStatus.error:
        background = _error(context);
        border = _error(context);
        foreground = Theme.of(context).colorScheme.onError;
      case StepStatus.disabled:
        background = Theme.of(context).colorScheme.onSurface.withValues(
          alpha: 0.08,
        );
        border = Colors.transparent;
        foreground = Theme.of(context).colorScheme.onSurface.withValues(
          alpha: 0.38,
        );
      case StepStatus.pending:
        background = Theme.of(context).colorScheme.surface;
        border = _pending(context);
        foreground = _pending(context);
    }

    final Widget child;
    if (step.icon != null) {
      child = step.icon!;
    } else {
      switch (step.status) {
        case StepStatus.completed:
          child = Icon(Icons.check, size: nodeSize * 0.6, color: foreground);
        case StepStatus.error:
          child = Icon(Icons.close, size: nodeSize * 0.6, color: foreground);
        case StepStatus.active:
        case StepStatus.pending:
        case StepStatus.disabled:
          child = Container(
            width: nodeSize * 0.4,
            height: nodeSize * 0.4,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          );
      }
    }

    return Container(
      key: Key('timeline-steps-node-$index'),
      width: nodeSize,
      height: nodeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 2),
      ),
      child: IconTheme(
        data: IconThemeData(color: foreground, size: nodeSize * 0.6),
        child: child,
      ),
    );
  }
}
