import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../models/proposal.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';
import 'project_proposals_screen.dart';
import 'submit_proposal_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

  Color _statusColor(ProjectStatus s) {
    return switch (s) {
      ProjectStatus.open => Colors.green,
      ProjectStatus.inProgress => Colors.blue,
      ProjectStatus.completed => Colors.grey,
      ProjectStatus.cancelled => Colors.red,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final auth = context.watch<AuthManager>();
    // Re-resolve so status/proposal changes made elsewhere show up live.
    final current = data.projectById(project.id) ?? project;
    final me = auth.currentUser;
    final isOwner = me != null && me.id == current.clientId;
    final proposals = data.proposalsForProject(current.id);
    final myProposal = me == null || isOwner
        ? null
        : data.activeProposal(projectId: current.id, bidderId: me.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Project Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(current.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _statusColor(current.status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  current.status.label,
                  style: TextStyle(color: _statusColor(current.status)),
                ),
              ),
              if (current.isRemote) ...[
                const SizedBox(width: 12),
                const Icon(Icons.public, size: 18),
                const Text('Remote'),
              ],
            ],
          ),
          const SizedBox(height: 24),
          Text('Description', style: Theme.of(context).textTheme.titleMedium),
          Text(current.description, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text('Required skills', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: current.requiredSkills.map((s) => Chip(label: Text(s))).toList(),
          ),
          const SizedBox(height: 16),
          Text('Budget', style: Theme.of(context).textTheme.titleMedium),
          if (current.budget != null)
            Text(
              '\$${current.budget!.toInt()} · ${current.budgetType.name}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.green.shade700),
            )
          else
            Text('Negotiable', style: Theme.of(context).textTheme.titleMedium),
          if (current.deadline != null) ...[
            const SizedBox(height: 16),
            Text('Deadline', style: Theme.of(context).textTheme.titleMedium),
            Text(MaterialLocalizations.of(context).formatFullDate(current.deadline!)),
          ],
          const SizedBox(height: 24),
          if (isOwner)
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProjectProposalsScreen(projectId: current.id),
                  ),
                );
              },
              icon: const Icon(Icons.inbox_outlined),
              label: Text('View Proposals (${proposals.length})'),
            )
          else if (myProposal != null)
            _MyProposalCard(proposal: myProposal)
          else if (current.status == ProjectStatus.open && me != null)
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SubmitProposalScreen(project: current),
                  ),
                );
              },
              icon: const Icon(Icons.send),
              label: const Text('Submit a Proposal'),
            ),
        ],
      ),
    );
  }
}

class _MyProposalCard extends StatelessWidget {
  const _MyProposalCard({required this.proposal});

  final Proposal proposal;

  @override
  Widget build(BuildContext context) {
    final pending = proposal.status == ProposalStatus.pending;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  pending ? Icons.hourglass_top : Icons.check_circle,
                  color: pending ? Colors.orange : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  pending ? 'Proposal submitted' : 'Proposal accepted — you\'re hired!',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Your bid: \$${proposal.bidAmount.toInt()}'
              '${proposal.bidType == BudgetType.hourly ? '/hr' : ' fixed'}',
            ),
            if (pending) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.read<DataManager>().withdrawProposal(proposal.id),
                child: const Text('Withdraw Proposal'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
