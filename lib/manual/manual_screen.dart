import 'package:flutter/material.dart';

/// A single screen of a [ManualSteps] onboarding flow.
///
/// Each screen renders its [content] centered inside a colored container and is
/// meant to be displayed full screen by [ManualSteps].
class ManualScreen extends StatelessWidget {
  /// Creates a screen with the given [content].
  const ManualScreen({
    super.key,
    this.backgroundColor = Colors.transparent,
    required this.content,
  });

  /// Color painted behind [content].
  final Color backgroundColor;

  /// The widget displayed in the center of the screen.
  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('manual-screen-container'),
      width: double.infinity,
      color: backgroundColor,
      padding: const EdgeInsets.all(40),
      child: Center(child: content),
    );
  }
}
