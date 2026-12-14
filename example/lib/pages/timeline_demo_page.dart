import 'package:flutter/material.dart';
import 'package:steps/steps.dart';

/// Demo of the [TimelineSteps] widget.
class TimelineDemoPage extends StatelessWidget {
  const TimelineDemoPage({super.key});

  static const String routeName = '/timeline';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Timeline steps')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: TimelineSteps(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            onStepTapped: (index) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Tapped step $index')),
              );
            },
            steps: const [
              StepItem(
                title: 'Order placed',
                subtitle: 'We received your order',
                timestamp: '09:24',
                status: StepStatus.completed,
              ),
              StepItem(
                title: 'Payment confirmed',
                subtitle: 'Visa ending in 4242',
                timestamp: '09:26',
                status: StepStatus.completed,
              ),
              StepItem(
                title: 'Out for delivery',
                subtitle: 'Driver is 10 minutes away',
                timestamp: '11:02',
                status: StepStatus.active,
                content: Card(
                  margin: EdgeInsets.only(top: 4),
                  child: ListTile(
                    leading: Icon(Icons.local_shipping_outlined),
                    title: Text('Courier: Alex'),
                    subtitle: Text('Call 555-0134 on arrival'),
                  ),
                ),
              ),
              StepItem(
                title: 'Attempted delivery',
                subtitle: 'Nobody was home, retry scheduled',
                timestamp: '13:40',
                status: StepStatus.error,
              ),
              StepItem(
                title: 'Return to sender',
                subtitle: 'Available after the retry window',
                status: StepStatus.disabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
