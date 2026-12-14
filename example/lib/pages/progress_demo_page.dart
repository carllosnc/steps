import 'package:flutter/material.dart';
import 'package:steps/steps.dart';

/// Demo of the [ProgressSteps] widget.
class ProgressDemoPage extends StatefulWidget {
  const ProgressDemoPage({super.key});

  static const String routeName = '/progress';

  @override
  State<ProgressDemoPage> createState() => _ProgressDemoPageState();
}

class _ProgressDemoPageState extends State<ProgressDemoPage> {
  final StepsController _controller = StepsController(totalSteps: 4);
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  String _plan = 'Starter';
  bool _productUpdates = true;

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress steps'),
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
          child: ProgressSteps(
            controller: _controller,
            steps: [
              StepItem(
                title: 'Your account',
                subtitle: 'Start with the basics',
                content: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              StepItem(
                title: 'Pick a plan',
                subtitle: 'You can change it at any time',
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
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
                    const SizedBox(height: 16),
                    Text(
                      _plan == 'Starter'
                          ? 'Free forever. Includes the core step widgets.'
                          : 'Includes priority support and every layout.',
                    ),
                  ],
                ),
              ),
              StepItem(
                title: 'Stay in the loop',
                subtitle: 'Choose what you want to hear about',
                content: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Product updates'),
                  subtitle: const Text('Release notes and new components'),
                  value: _productUpdates,
                  onChanged: (value) {
                    setState(() => _productUpdates = value);
                  },
                ),
              ),
              StepItem(
                title: 'Review',
                subtitle: 'Everything look right?',
                content: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ReviewRow(
                          label: 'Name',
                          value: _nameController.text.isEmpty
                              ? 'Not provided'
                              : _nameController.text,
                        ),
                        _ReviewRow(
                          label: 'Email',
                          value: _emailController.text.isEmpty
                              ? 'Not provided'
                              : _emailController.text,
                        ),
                        _ReviewRow(label: 'Plan', value: _plan),
                        _ReviewRow(
                          label: 'Product updates',
                          value: _productUpdates ? 'Enabled' : 'Disabled',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            onCompleted: _submit,
          ),
        ),
      ),
    );
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('Account created for ${_plan.toLowerCase()} plan')),
    );
    _controller.jumpTo(0);
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
