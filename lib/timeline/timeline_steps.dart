import 'package:flutter/material.dart';

import '../core/step_item.dart';
import '../core/steps_theme.dart';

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
    this.theme,
    this.padding,
    this.connectorColor,
    this.nodeBuilder,
    this.connectorBuilder,
    this.itemBuilder,
    this.contentBuilder,
    this.timestampBuilder,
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

  /// Theme applied to this widget.
  ///
  /// Overrides a [StepsTheme] ancestor but is overridden by explicit widget
  /// parameters such as [activeColor] and [nodeSize].
  final StepsThemeData? theme;

  /// Padding applied around the timeline list.
  ///
  /// Overrides [StepsThemeData.padding].
  final EdgeInsetsGeometry? padding;

  /// Color of every connector line.
  ///
  /// When omitted completed steps use [completedColor] and other steps use
  /// [pendingColor]. Overrides [StepsThemeData.connectorColor].
  final Color? connectorColor;

  /// Builds a custom node for a timeline entry.
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
  )? nodeBuilder;

  /// Builds a custom connector below a timeline entry.
  ///
  /// Only called for entries that are not the last one. [isLast] is included
  /// for convenience and is always `false`.
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
    bool isLast,
  )? connectorBuilder;

  /// Builds a completely custom timeline entry, replacing the node, connector
  /// and content area for that step.
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
  )? itemBuilder;

  /// Builds the content area below a timeline entry.
  ///
  /// Replaces the default [StepItem.content].
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
  )? contentBuilder;

  /// Builds a custom timestamp for a timeline entry.
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
  )? timestampBuilder;

  @override
  Widget build(BuildContext context) {
    final resolvedTheme =
        const StepsThemeData().merge(StepsTheme.maybeOf(context)).merge(theme);
    final resolvedPadding = padding ?? resolvedTheme.padding ?? EdgeInsets.zero;
    final resolvedNodeSize =
        nodeSize == 24.0 ? resolvedTheme.nodeSize ?? nodeSize : nodeSize;
    final resolvedLineWidth =
        lineWidth == 2.0 ? resolvedTheme.lineWidth ?? lineWidth : lineWidth;

    return Padding(
      padding: resolvedPadding,
      child: ListView.builder(
        key: const Key('timeline-steps-list'),
        shrinkWrap: shrinkWrap,
        physics: physics,
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final step = steps[index];
          if (itemBuilder != null) {
            return itemBuilder!(context, step, index);
          }
          return _TimelineStep(
            step: step,
            index: index,
            isLast: index == steps.length - 1,
            onTap: onStepTapped == null ? null : () => onStepTapped!(index),
            theme: resolvedTheme,
            activeColor: activeColor,
            completedColor: completedColor,
            errorColor: errorColor,
            pendingColor: pendingColor,
            connectorColor: connectorColor,
            lineWidth: resolvedLineWidth,
            nodeSize: resolvedNodeSize,
            nodeBuilder: nodeBuilder,
            connectorBuilder: connectorBuilder,
            contentBuilder: contentBuilder,
            timestampBuilder: timestampBuilder,
          );
        },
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
    required this.theme,
    required this.activeColor,
    required this.completedColor,
    required this.errorColor,
    required this.pendingColor,
    required this.connectorColor,
    required this.lineWidth,
    required this.nodeSize,
    required this.nodeBuilder,
    required this.connectorBuilder,
    required this.contentBuilder,
    required this.timestampBuilder,
  });

  final StepItem step;
  final int index;
  final bool isLast;
  final VoidCallback? onTap;
  final StepsThemeData theme;
  final Color? activeColor;
  final Color? completedColor;
  final Color? errorColor;
  final Color? pendingColor;
  final Color? connectorColor;
  final double lineWidth;
  final double nodeSize;
  final Widget Function(BuildContext context, StepItem step, int index)?
      nodeBuilder;
  final Widget Function(
    BuildContext context,
    StepItem step,
    int index,
    bool isLast,
  )? connectorBuilder;
  final Widget Function(BuildContext context, StepItem step, int index)?
      contentBuilder;
  final Widget Function(BuildContext context, StepItem step, int index)?
      timestampBuilder;

  Color _active(BuildContext context) =>
      activeColor ?? theme.activeColor ?? Theme.of(context).colorScheme.primary;

  Color _completed(BuildContext context) =>
      completedColor ?? theme.completedColor ?? Colors.green;

  Color _error(BuildContext context) =>
      errorColor ?? theme.errorColor ?? Theme.of(context).colorScheme.error;

  Color _pending(BuildContext context) =>
      pendingColor ??
      theme.pendingColor ??
      Theme.of(context).colorScheme.outlineVariant;

  Color _connector(BuildContext context) {
    if (connectorColor != null) {
      return connectorColor!;
    }
    if (theme.connectorColor != null) {
      return theme.connectorColor!;
    }
    return step.status == StepStatus.completed
        ? _completed(context)
        : _pending(context);
  }

  @override
  Widget build(BuildContext context) {
    final materialTheme = Theme.of(context);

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
                      child: connectorBuilder != null
                          ? KeyedSubtree(
                              key: Key('timeline-steps-line-$index'),
                              child: connectorBuilder!(
                                context,
                                step,
                                index,
                                isLast,
                              ),
                            )
                          : Container(
                              key: Key('timeline-steps-line-$index'),
                              width: lineWidth,
                              color: _connector(context),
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
                            style: (theme.titleStyle ??
                                    materialTheme.textTheme.titleSmall)
                                ?.copyWith(
                              color: step.status == StepStatus.disabled
                                  ? materialTheme.colorScheme.onSurface
                                      .withValues(alpha: 0.38)
                                  : materialTheme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (step.timestamp != null) ...[
                          const SizedBox(width: 8),
                          timestampBuilder?.call(context, step, index) ??
                              Text(
                                step.timestamp!,
                                key: Key('timeline-steps-timestamp-$index'),
                                style: (theme.timestampStyle ??
                                        materialTheme.textTheme.labelSmall)
                                    ?.copyWith(
                                  color: materialTheme
                                      .colorScheme.onSurfaceVariant,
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
                        style: (theme.subtitleStyle ??
                                materialTheme.textTheme.bodySmall)
                            ?.copyWith(
                          color: materialTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    if (contentBuilder != null || step.content != null) ...[
                      const SizedBox(height: 8),
                      KeyedSubtree(
                        key: Key('timeline-steps-content-$index'),
                        child: contentBuilder?.call(context, step, index) ??
                            step.content!,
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
    if (nodeBuilder != null) {
      return KeyedSubtree(
        key: Key('timeline-steps-node-$index'),
        child: nodeBuilder!(context, step, index),
      );
    }

    final materialTheme = Theme.of(context);
    final Color background;
    final Color border;
    final Color foreground;

    switch (step.status) {
      case StepStatus.completed:
        background = _completed(context);
        border = _completed(context);
        foreground = Colors.white;
      case StepStatus.active:
        background = materialTheme.colorScheme.surface;
        border = _active(context);
        foreground = _active(context);
      case StepStatus.error:
        background = _error(context);
        border = _error(context);
        foreground = materialTheme.colorScheme.onError;
      case StepStatus.disabled:
        background = theme.disabledColor?.withValues(alpha: 0.12) ??
            materialTheme.colorScheme.onSurface.withValues(alpha: 0.08);
        border = Colors.transparent;
        foreground = theme.disabledColor ??
            materialTheme.colorScheme.onSurface.withValues(alpha: 0.38);
      case StepStatus.pending:
        background = materialTheme.colorScheme.surface;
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
