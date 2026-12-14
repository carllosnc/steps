import 'package:flutter/material.dart';

import 'manual_demo_page.dart';
import 'progress_demo_page.dart';
import 'stepper_demo_page.dart';
import 'timeline_demo_page.dart';

/// Home screen listing every step variation.
class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Steps')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Step components for Flutter',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Onboarding flows, progress based forms, multi-step '
                    'wizards and status timelines, all built from the same '
                    'StepItem model.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Onboarding'),
          _DemoTile(
            icon: Icons.swipe,
            title: 'Manual steps',
            subtitle: 'Swipeable full screen onboarding pages',
            routeName: ManualDemoPage.routeName,
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Forms and surveys'),
          _DemoTile(
            icon: Icons.linear_scale,
            title: 'Progress steps',
            subtitle: 'Compact flow with a segmented progress bar',
            routeName: ProgressDemoPage.routeName,
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Wizards'),
          _DemoTile(
            icon: Icons.view_week_outlined,
            title: 'Stepper steps - horizontal',
            subtitle: 'Checkout style wizard with a header bar',
            routeName: StepperDemoPage.horizontalRouteName,
          ),
          const SizedBox(height: 12),
          _DemoTile(
            icon: Icons.view_stream_outlined,
            title: 'Stepper steps - vertical',
            subtitle: 'Expanded step list for longer forms',
            routeName: StepperDemoPage.verticalRouteName,
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Tracking'),
          _DemoTile(
            icon: Icons.timeline,
            title: 'Timeline steps',
            subtitle: 'Status timeline for orders, checklists and logs',
            routeName: TimelineDemoPage.routeName,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DemoTile extends StatelessWidget {
  const _DemoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.routeName,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String routeName;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(context, routeName),
      ),
    );
  }
}
