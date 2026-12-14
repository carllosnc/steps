import 'package:flutter/material.dart';

import 'pages/gallery_page.dart';
import 'pages/manual_demo_page.dart';
import 'pages/progress_demo_page.dart';
import 'pages/stepper_demo_page.dart';
import 'pages/timeline_demo_page.dart';

void main() {
  runApp(const StepsExampleApp());
}

/// Example app showcasing every widget provided by the `steps` package.
class StepsExampleApp extends StatelessWidget {
  const StepsExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Steps',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF4F46E5)),
      home: const GalleryPage(),
      routes: {
        ManualDemoPage.routeName: (context) => const ManualDemoPage(),
        ProgressDemoPage.routeName: (context) => const ProgressDemoPage(),
        StepperDemoPage.horizontalRouteName: (context) =>
            const StepperDemoPage(direction: Axis.horizontal),
        StepperDemoPage.verticalRouteName: (context) =>
            const StepperDemoPage(direction: Axis.vertical),
        TimelineDemoPage.routeName: (context) => const TimelineDemoPage(),
      },
    );
  }
}
