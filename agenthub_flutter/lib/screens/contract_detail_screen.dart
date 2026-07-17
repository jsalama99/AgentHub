import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/contract.dart';
import '../models/project.dart';
import '../models/review.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';

class ContractDetailScreen extends StatelessWidget {
  const ContractDetailScreen({super.key, required this.contractId});

  final String contractId;

  Color _statusColor(ContractStatus s) {
    return switch (s) {
      ContractStatus.active => Colors.blue,
      ContractStatus.completed => Colors.green,
      ContractStatus.cancelled => Colors.red,
    };
  }

  Future<void> _addMilestone(BuildContext context) async {
    final data = context.read<DataManager>();
    final title = TextEditingController();
    final amount = TextEditingController();

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Milestone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Title'),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amount,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (\$, optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, title.text.trim().isNotEmpty),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (added == true) {
      data.addMilestone(
        contractId,
        Milestone(
          id: const Uuid().v4(),
          title: title.text.trim(),
          amount: double.tryParse(amount.text.trim()),
          createdAt: DateTime.now(),
        ),
      );
    }
    title.dispose();
    amount.dispose();
  }

  Future<void> _endContract(BuildContext context, {required bool completed}) async {
    final data = context.read<DataManager>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(completed ? 'Complete contract?' : 'Cancel contract?'),
        content: Text(
          completed
              ? 'This marks the project as completed. You can leave a review afterwards.'
              : 'This ends the contract without completion and reopens the project for new proposals.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(completed ? 'Complete' : 'Cancel Contract'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      data.endContract(contractId, completed: completed);
    }
  }

  Future<void> _leaveReview(BuildContext context, Contract contract, String myId, String myName) async {
    final data = context.read<DataManager>();
    final revieweeId = myId == contract.clientId ? contract.freelancerId : contract.clientId;
    final comment = TextEditingController();
    var rating = 5.0;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Leave a Review'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final filled = i < rating;
                  return IconButton(
                    icon: Icon(filled ? Icons.star : Icons.star_border, color: Colors.amber),
                    onPressed: () => setState(() => rating = i + 1.0),
                  );
                }),
              ),
              TextField(
                controller: comment,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Share your experience...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
          ],
        ),
      ),
    );

    if (submitted == true) {
      try {
        data.submitReview(Review(
          id: const Uuid().v4(),
          contractId: contract.id,
          projectId: contract.projectId,
          reviewerId: myId,
          reviewerName: myName,
          revieweeId: revieweeId,
          rating: rating,
          comment: comment.text.trim(),
          createdAt: DateTime.now(),
        ));
      } on StateError catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
        }
      }
    }
    comment.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final auth = context.watch<AuthManager>();
    final contract = data.contractById(contractId);
    final me = auth.currentUser;

    if (contract == null || me == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Contract')),
        body: const Center(child: Text('Contract not found')),
      );
    }

    final isClient = me.id == contract.clientId;
    final isFreelancer = me.id == contract.freelancerId;
    final active = contract.status == ContractStatus.active;
    final contractReviews = data.reviewsForContract(contract.id);
    final canReview = contract.status == ContractStatus.completed &&
        (isClient || isFreelancer) &&
        !data.hasReviewed(contractId: contract.id, reviewerId: me.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Contract')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            contract.projectTitle,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor(contract.status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  contract.status.label,
                  style: TextStyle(color: _statusColor(contract.status)),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '\$${contract.amount.toInt()}${contract.bidType == BudgetType.hourly ? '/hr' : ' fixed'}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(isClient ? 'Freelancer' : 'Working for'),
                  subtitle: Text(isClient ? contract.freelancerName : 'Client'),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: const Text('Started'),
                  subtitle: Text(MaterialLocalizations.of(context).formatFullDate(contract.startedAt)),
                ),
                if (contract.completedAt != null)
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('Ended'),
                    subtitle: Text(MaterialLocalizations.of(context).formatFullDate(contract.completedAt!)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Milestones', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              if (isClient && active)
                TextButton.icon(
                  onPressed: () => _addMilestone(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
            ],
          ),
          if (contract.milestones.isEmpty)
            Text('No milestones yet', style: Theme.of(context).textTheme.bodySmall)
          else
            ...contract.milestones.map((m) => _MilestoneTile(
                  contractId: contract.id,
                  milestone: m,
                  isClient: isClient,
                  isFreelancer: isFreelancer,
                  contractActive: active,
                )),
          if (contractReviews.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Reviews', style: Theme.of(context).textTheme.titleMedium),
            ...contractReviews.map((r) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.rate_review_outlined),
                    title: Row(
                      children: [
                        Text(r.reviewerName),
                        const SizedBox(width: 8),
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        Text(r.rating.toStringAsFixed(1)),
                      ],
                    ),
                    subtitle: r.comment.isEmpty ? null : Text(r.comment),
                  ),
                )),
          ],
          const SizedBox(height: 24),
          if (isClient && active) ...[
            FilledButton.icon(
              onPressed: () => _endContract(context, completed: true),
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Complete Contract'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _endContract(context, completed: false),
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Cancel Contract'),
            ),
          ],
          if (canReview)
            FilledButton.icon(
              onPressed: () => _leaveReview(context, contract, me.id, me.name),
              icon: const Icon(Icons.star_outline),
              label: const Text('Leave a Review'),
            ),
        ],
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    required this.contractId,
    required this.milestone,
    required this.isClient,
    required this.isFreelancer,
    required this.contractActive,
  });

  final String contractId;
  final Milestone milestone;
  final bool isClient;
  final bool isFreelancer;
  final bool contractActive;

  @override
  Widget build(BuildContext context) {
    final data = context.read<DataManager>();

    final (icon, color) = switch (milestone.status) {
      MilestoneStatus.pending => (Icons.radio_button_unchecked, Colors.grey),
      MilestoneStatus.submitted => (Icons.hourglass_top, Colors.orange),
      MilestoneStatus.approved => (Icons.check_circle, Colors.green),
    };

    Widget? action;
    if (contractActive && isFreelancer && milestone.status == MilestoneStatus.pending) {
      action = TextButton(
        onPressed: () => data.setMilestoneStatus(contractId, milestone.id, MilestoneStatus.submitted),
        child: const Text('Submit'),
      );
    } else if (contractActive && isClient && milestone.status == MilestoneStatus.submitted) {
      action = TextButton(
        onPressed: () => data.setMilestoneStatus(contractId, milestone.id, MilestoneStatus.approved),
        child: const Text('Approve'),
      );
    }

    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(milestone.title),
        subtitle: Text(
          [
            if (milestone.amount != null) '\$${milestone.amount!.toInt()}',
            milestone.status.label,
          ].join(' · '),
        ),
        trailing: action,
      ),
    );
  }
}
