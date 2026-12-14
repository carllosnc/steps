import 'package:flutter/material.dart';
import 'package:steps/steps.dart';

/// Demo of the [ManualSteps] onboarding flow.
class ManualDemoPage extends StatelessWidget {
  const ManualDemoPage({super.key});

  static const String routeName = '/manual';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ManualSteps(
        backgroundColor: Colors.black,
        dotColor: Colors.white38,
        selectedDotColor: Colors.white,
        onSkip: () => Navigator.of(context).pop(),
        onExit: () => Navigator.of(context).pop(),
        skipText: const Text(
          'Skip',
          style: TextStyle(color: Colors.white),
        ),
        screens: [
          _screen(
            color: const Color(0xFFE53935),
            asset: 'lib/assets/01.png',
            title: 'Welcome to Steps',
            description:
                'Build onboarding flows, wizards and timelines with a small '
                'set of composable widgets.',
          ),
          _screen(
            color: const Color(0xFFF57C00),
            asset: 'lib/assets/02.png',
            title: 'Swipe through pages',
            description:
                'ManualSteps handles the page view, indicator dots and '
                'navigation buttons for you.',
          ),
          _screen(
            color: const Color(0xFF1E88E5),
            asset: 'lib/assets/03.png',
            title: 'Make it yours',
            description:
                'Customize colors, buttons, dots and labels, or plug in a '
                'StepsController to drive the flow from your own state.',
          ),
          _screen(
            color: const Color(0xFF5E35B1),
            asset: 'lib/assets/04.png',
            title: 'Ready to go',
            description:
                'The exit button replaces the next button on the last page. '
                'Tap it to close the demo.',
          ),
        ],
      ),
    );
  }

  ManualScreen _screen({
    required Color color,
    required String asset,
    required String title,
    required String description,
  }) {
    return ManualScreen(
      backgroundColor: color,
      content: _OnboardingContent(
        asset: asset,
        title: title,
        description: description,
      ),
    );
  }
}

class _OnboardingContent extends StatelessWidget {
  const _OnboardingContent({
    required this.asset,
    required this.title,
    required this.description,
  });

  final String asset;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(asset, width: 220),
        const SizedBox(height: 24),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
