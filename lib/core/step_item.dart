import 'package:flutter/widgets.dart';

/// Describes the visual state of a step.
enum StepStatus {
  /// The step has not been reached yet.
  pending,

  /// The step is currently in progress.
  active,

  /// The step has been finished.
  completed,

  /// The step failed or needs attention.
  error,

  /// The step cannot be interacted with.
  disabled,
}

/// Immutable description of a single step used by the step widgets.
///
/// [title] is always required. Every other field is optional so the same data
/// class can be reused by the progress, stepper and timeline variations.
@immutable
class StepItem {
  /// Creates a step with the given [title].
  const StepItem({
    required this.title,
    this.subtitle,
    this.content,
    this.icon,
    this.status = StepStatus.pending,
    this.timestamp,
  });

  /// Short label of the step, for example `"Shipping address"`.
  final String title;

  /// Optional supporting text rendered below [title].
  final String? subtitle;

  /// Optional widget rendered when the step is active.
  final Widget? content;

  /// Optional icon replacing the default node icon or number.
  final Widget? icon;

  /// The current status of the step.
  final StepStatus status;

  /// Optional timestamp, typically used by timeline based layouts.
  final String? timestamp;

  /// Creates a copy of this step with the given fields replaced by new values.
  StepItem copyWith({
    String? title,
    String? subtitle,
    Widget? content,
    Widget? icon,
    StepStatus? status,
    String? timestamp,
  }) {
    return StepItem(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      content: content ?? this.content,
      icon: icon ?? this.icon,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() =>
      'StepItem(title: $title, status: ${status.name}, '
      'subtitle: $subtitle, timestamp: $timestamp)';
}
