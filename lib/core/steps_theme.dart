import 'package:flutter/material.dart';

/// Visual configuration shared by the step widgets.
///
/// A [StepsThemeData] groups the colors, text styles, geometry and button
/// styles used by [ManualSteps], [ProgressSteps], [StepperSteps] and
/// [TimelineSteps]. Every field is optional: a `null` field means "fall back to
/// the next layer".
///
/// Styles are resolved from highest to lowest priority:
///
/// 1. Explicit widget parameters, for example `ManualSteps.dotColor`.
/// 2. The widget's own `theme` parameter.
/// 3. The closest ancestor [StepsTheme].
/// 4. Defaults from the ambient Material [ThemeData].
@immutable
class StepsThemeData {
  /// Creates a theme data set.
  ///
  /// All parameters are optional. When a field is omitted the corresponding
  /// color, text style or geometry value is inherited from the next layer, or
  /// from the Material [ThemeData] when no other layer provides it.
  const StepsThemeData({
    this.activeColor,
    this.completedColor,
    this.errorColor,
    this.pendingColor,
    this.disabledColor,
    this.inactiveColor,
    this.connectorColor,
    this.backgroundColor,
    this.titleStyle,
    this.subtitleStyle,
    this.counterStyle,
    this.timestampStyle,
    this.padding,
    this.nodeSize,
    this.lineWidth,
    this.borderRadius,
    this.dotSize,
    this.activeDotSize,
    this.dotSpacing,
    this.primaryButtonStyle,
    this.secondaryButtonStyle,
    this.textButtonStyle,
  });

  /// Color of the active step, node or progress segment.
  final Color? activeColor;

  /// Color of completed steps, nodes and matching connectors.
  final Color? completedColor;

  /// Color of steps or nodes that need attention.
  final Color? errorColor;

  /// Color of pending steps, nodes and connectors.
  final Color? pendingColor;

  /// Color used for disabled steps and nodes.
  final Color? disabledColor;

  /// Color of inactive progress segments, dots and tracks.
  final Color? inactiveColor;

  /// Color of the lines connecting steps.
  final Color? connectorColor;

  /// Background color painted behind a step widget.
  final Color? backgroundColor;

  /// Text style of step titles.
  final TextStyle? titleStyle;

  /// Text style of step subtitles and descriptions.
  final TextStyle? subtitleStyle;

  /// Text style of counters such as "Step 1 of 3".
  final TextStyle? counterStyle;

  /// Text style of timestamps.
  final TextStyle? timestampStyle;

  /// Padding applied around the contents of a step widget.
  final EdgeInsetsGeometry? padding;

  /// Diameter of stepper and timeline nodes.
  final double? nodeSize;

  /// Thickness of progress bars and connector lines.
  final double? lineWidth;

  /// Corner radius of progress bars, nodes and cards.
  final BorderRadiusGeometry? borderRadius;

  /// Diameter of the inactive page indicator dots in [ManualSteps].
  final double? dotSize;

  /// Diameter of the active page indicator dot in [ManualSteps].
  final double? activeDotSize;

  /// Spacing between page indicator dots in [ManualSteps].
  final double? dotSpacing;

  /// Style of primary actions such as "Next", "Continue" and "Finish".
  final ButtonStyle? primaryButtonStyle;

  /// Style of secondary actions such as "Back" and "Previous".
  final ButtonStyle? secondaryButtonStyle;

  /// Style of text-only actions such as "Skip".
  final ButtonStyle? textButtonStyle;

  /// Creates a copy of this theme with the given fields replaced by new values.
  ///
  /// Fields that are omitted keep their current value. Because every field is
  /// nullable, this method cannot clear a field; create a new
  /// [StepsThemeData] to do that.
  StepsThemeData copyWith({
    Color? activeColor,
    Color? completedColor,
    Color? errorColor,
    Color? pendingColor,
    Color? disabledColor,
    Color? inactiveColor,
    Color? connectorColor,
    Color? backgroundColor,
    TextStyle? titleStyle,
    TextStyle? subtitleStyle,
    TextStyle? counterStyle,
    TextStyle? timestampStyle,
    EdgeInsetsGeometry? padding,
    double? nodeSize,
    double? lineWidth,
    BorderRadiusGeometry? borderRadius,
    double? dotSize,
    double? activeDotSize,
    double? dotSpacing,
    ButtonStyle? primaryButtonStyle,
    ButtonStyle? secondaryButtonStyle,
    ButtonStyle? textButtonStyle,
  }) {
    return StepsThemeData(
      activeColor: activeColor ?? this.activeColor,
      completedColor: completedColor ?? this.completedColor,
      errorColor: errorColor ?? this.errorColor,
      pendingColor: pendingColor ?? this.pendingColor,
      disabledColor: disabledColor ?? this.disabledColor,
      inactiveColor: inactiveColor ?? this.inactiveColor,
      connectorColor: connectorColor ?? this.connectorColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      titleStyle: titleStyle ?? this.titleStyle,
      subtitleStyle: subtitleStyle ?? this.subtitleStyle,
      counterStyle: counterStyle ?? this.counterStyle,
      timestampStyle: timestampStyle ?? this.timestampStyle,
      padding: padding ?? this.padding,
      nodeSize: nodeSize ?? this.nodeSize,
      lineWidth: lineWidth ?? this.lineWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      dotSize: dotSize ?? this.dotSize,
      activeDotSize: activeDotSize ?? this.activeDotSize,
      dotSpacing: dotSpacing ?? this.dotSpacing,
      primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
      secondaryButtonStyle: secondaryButtonStyle ?? this.secondaryButtonStyle,
      textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    );
  }

  /// Merges [other] into this theme.
  ///
  /// Every non-null field of [other] takes precedence over the corresponding
  /// field of this instance. Returns this instance when [other] is `null`.
  ///
  /// ```dart
  /// const StepsThemeData(activeColor: Colors.red)
  ///     .merge(const StepsThemeData(activeColor: Colors.blue));
  /// // activeColor is Colors.blue
  /// ```
  StepsThemeData merge(StepsThemeData? other) {
    if (other == null) {
      return this;
    }
    return StepsThemeData(
      activeColor: other.activeColor ?? activeColor,
      completedColor: other.completedColor ?? completedColor,
      errorColor: other.errorColor ?? errorColor,
      pendingColor: other.pendingColor ?? pendingColor,
      disabledColor: other.disabledColor ?? disabledColor,
      inactiveColor: other.inactiveColor ?? inactiveColor,
      connectorColor: other.connectorColor ?? connectorColor,
      backgroundColor: other.backgroundColor ?? backgroundColor,
      titleStyle: other.titleStyle ?? titleStyle,
      subtitleStyle: other.subtitleStyle ?? subtitleStyle,
      counterStyle: other.counterStyle ?? counterStyle,
      timestampStyle: other.timestampStyle ?? timestampStyle,
      padding: other.padding ?? padding,
      nodeSize: other.nodeSize ?? nodeSize,
      lineWidth: other.lineWidth ?? lineWidth,
      borderRadius: other.borderRadius ?? borderRadius,
      dotSize: other.dotSize ?? dotSize,
      activeDotSize: other.activeDotSize ?? activeDotSize,
      dotSpacing: other.dotSpacing ?? dotSpacing,
      primaryButtonStyle: other.primaryButtonStyle ?? primaryButtonStyle,
      secondaryButtonStyle: other.secondaryButtonStyle ?? secondaryButtonStyle,
      textButtonStyle: other.textButtonStyle ?? textButtonStyle,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is StepsThemeData &&
        other.activeColor == activeColor &&
        other.completedColor == completedColor &&
        other.errorColor == errorColor &&
        other.pendingColor == pendingColor &&
        other.disabledColor == disabledColor &&
        other.inactiveColor == inactiveColor &&
        other.connectorColor == connectorColor &&
        other.backgroundColor == backgroundColor &&
        other.titleStyle == titleStyle &&
        other.subtitleStyle == subtitleStyle &&
        other.counterStyle == counterStyle &&
        other.timestampStyle == timestampStyle &&
        other.padding == padding &&
        other.nodeSize == nodeSize &&
        other.lineWidth == lineWidth &&
        other.borderRadius == borderRadius &&
        other.dotSize == dotSize &&
        other.activeDotSize == activeDotSize &&
        other.dotSpacing == dotSpacing &&
        other.primaryButtonStyle == primaryButtonStyle &&
        other.secondaryButtonStyle == secondaryButtonStyle &&
        other.textButtonStyle == textButtonStyle;
  }

  @override
  int get hashCode => Object.hashAll([
        activeColor,
        completedColor,
        errorColor,
        pendingColor,
        disabledColor,
        inactiveColor,
        connectorColor,
        backgroundColor,
        titleStyle,
        subtitleStyle,
        counterStyle,
        timestampStyle,
        padding,
        nodeSize,
        lineWidth,
        borderRadius,
        dotSize,
        activeDotSize,
        dotSpacing,
        primaryButtonStyle,
        secondaryButtonStyle,
        textButtonStyle,
      ]);
}

/// Inherited widget that provides a [StepsThemeData] to step widgets.
///
/// Wrap any part of the widget tree with a [StepsTheme] to style all step
/// widgets below it. A widget's own `theme` parameter overrides this inherited
/// data, and explicit widget parameters override both.
///
/// ```dart
/// StepsTheme(
///   data: const StepsThemeData(
///     activeColor: Colors.indigo,
///     completedColor: Colors.teal,
///   ),
///   child: StepperSteps(steps: steps),
/// )
/// ```
class StepsTheme extends InheritedWidget {
  /// Creates an inherited step theme using [data].
  const StepsTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The theme data exposed to descendants.
  final StepsThemeData data;

  /// Returns the closest [StepsThemeData] in scope, or `null` when there is
  /// none.
  static StepsThemeData? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<StepsTheme>()?.data;
  }

  /// Returns the closest [StepsThemeData] in scope.
  ///
  /// When no [StepsTheme] is present an empty [StepsThemeData] is returned, so
  /// callers can always rely on a non-null value.
  static StepsThemeData of(BuildContext context) {
    return maybeOf(context) ?? const StepsThemeData();
  }

  @override
  bool updateShouldNotify(StepsTheme oldWidget) => data != oldWidget.data;
}
