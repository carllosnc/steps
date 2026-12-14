import 'package:flutter/material.dart';
import 'package:steps/steps.dart';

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
        ProgressDemoPage.routeName: (context) => const StepsTheme(
              data: StepsThemeData(
                activeColor: Color(0xFF4F46E5),
                inactiveColor: Color(0xFFE0E7FF),
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: ProgressDemoPage(),
            ),
        StepperDemoPage.horizontalRouteName: (context) =>
            const StepperDemoPage(direction: Axis.horizontal),
        StepperDemoPage.verticalRouteName: (context) =>
            const StepperDemoPage(direction: Axis.vertical),
        TimelineDemoPage.routeName: (context) => const StepsTheme(
              data: StepsThemeData(
                activeColor: Color(0xFFF59E0B),
                completedColor: Color(0xFF10B981),
                connectorColor: Color(0xFFCBD5E1),
                titleStyle: TextStyle(fontWeight: FontWeight.w700),
                timestampStyle: TextStyle(letterSpacing: 0.4),
              ),
              child: TimelineDemoPage(),
            ),
      },
    );
  }
}
