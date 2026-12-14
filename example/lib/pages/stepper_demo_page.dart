import 'package:flutter/material.dart';
import 'package:steps/steps.dart';

/// Demo of the [StepperSteps] widget in both directions.
class StepperDemoPage extends StatefulWidget {
  const StepperDemoPage({super.key, required this.direction});

  static const String horizontalRouteName = '/stepper-horizontal';
  static const String verticalRouteName = '/stepper-vertical';

  /// Layout used by the demo.
  final Axis direction;

  @override
  State<StepperDemoPage> createState() => _StepperDemoPageState();
}

class _StepperDemoPageState extends State<StepperDemoPage> {
  final StepsController _controller = StepsController(totalSteps: 3);
  final TextEditingController _nameController = TextEditingController();

  String _plan = 'Starter';
  bool _newsletter = true;

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.direction == Axis.horizontal;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          horizontal ? 'Horizontal stepper' : 'Vertical stepper',
        ),
        actions: [
          IconButton(
            tooltip: 'Restart',
            onPressed: () => _controller.jumpTo(0),
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: StepperSteps(
            controller: _controller,
            direction: widget.direction,
            steps: [
              StepItem(
                title: 'Account',
                subtitle: 'Who is checking out?',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A name is required before you can continue.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StepItem(
                title: 'Plan',
                subtitle: 'Choose a subscription',
                content: Wrap(
                  spacing: 8,
                  children: [
                    for (final plan in const ['Starter', 'Pro', 'Team'])
                      ChoiceChip(
                        label: Text(plan),
                        selected: _plan == plan,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _plan = plan);
                          }
                        },
                      ),
                  ],
                ),
              ),
              StepItem(
                title: 'Confirm',
                subtitle: 'Review and finish',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SummaryRow(label: 'Name', value: _nameController.text),
                    _SummaryRow(label: 'Plan', value: _plan),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Send me the newsletter'),
                      value: _newsletter,
                      onChanged: (value) {
                        setState(() => _newsletter = value);
                      },
                    ),
                  ],
                ),
              ),
            ],
            canContinue: (currentStep) {
              if (currentStep == 0) {
                return _nameController.text.trim().isNotEmpty;
              }
              return true;
            },
            onCompleted: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Checkout complete')),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
