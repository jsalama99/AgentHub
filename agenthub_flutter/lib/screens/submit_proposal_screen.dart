import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/project.dart';
import '../models/proposal.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';

class SubmitProposalScreen extends StatefulWidget {
  const SubmitProposalScreen({super.key, required this.project});

  final Project project;

  @override
  State<SubmitProposalScreen> createState() => _SubmitProposalScreenState();
}

class _SubmitProposalScreenState extends State<SubmitProposalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _days = TextEditingController();
  final _coverLetter = TextEditingController();
  late BudgetType _bidType;

  @override
  void initState() {
    super.initState();
    _bidType = widget.project.budgetType == BudgetType.hourly ? BudgetType.hourly : BudgetType.fixed;
    if (widget.project.budget != null) {
      _amount.text = widget.project.budget!.toInt().toString();
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _days.dispose();
    _coverLetter.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthManager>();
    final data = context.read<DataManager>();
    final user = auth.currentUser;
    if (user == null) return;

    final proposal = Proposal(
      id: const Uuid().v4(),
      projectId: widget.project.id,
      bidderId: user.id,
      bidderName: user.name,
      coverLetter: _coverLetter.text.trim(),
      bidAmount: double.parse(_amount.text.trim()),
      bidType: _bidType,
      estimatedDays: _days.text.trim().isEmpty ? null : int.parse(_days.text.trim()),
      createdAt: DateTime.now(),
    );

    final messenger = ScaffoldMessenger.of(context);
    try {
      data.submitProposal(proposal);
    } on StateError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }

    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Proposal submitted')));
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;

    return Scaffold(
      appBar: AppBar(title: const Text('Submit a Proposal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(project.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            if (project.budget != null)
              Text(
                'Client budget: \$${project.budget!.toInt()} · ${project.budgetType.name}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor),
              ),
            const SizedBox(height: 24),
            Text('Your bid', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<BudgetType>(
              segments: const [
                ButtonSegment(value: BudgetType.fixed, label: Text('Fixed price')),
                ButtonSegment(value: BudgetType.hourly, label: Text('Hourly')),
              ],
              selected: {_bidType},
              onSelectionChanged: (s) => setState(() => _bidType = s.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _bidType == BudgetType.hourly ? 'Hourly rate (\$)' : 'Total amount (\$)',
                prefixText: '\$ ',
                border: const OutlineInputBorder(),
              ),
              validator: (v) {
                final n = double.tryParse(v?.trim() ?? '');
                if (n == null || n <= 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _days,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimated duration (days, optional)',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = int.tryParse(v.trim());
                if (n == null || n <= 0) return 'Enter a valid number of days';
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text('Cover letter', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _coverLetter,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Introduce yourself and explain why you\'re a great fit for this project...',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().length < 30) {
                  return 'Cover letter should be at least 30 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send),
              label: const Text('Submit Proposal'),
            ),
          ],
        ),
      ),
    );
  }
}
