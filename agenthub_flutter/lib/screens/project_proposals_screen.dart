import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../models/proposal.dart';
import '../services/data_manager.dart';
import 'agent_detail_screen.dart';

/// Client-side review of the bids on one of their projects.
class ProjectProposalsScreen extends StatelessWidget {
  const ProjectProposalsScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final project = data.projectById(projectId);
    final proposals = data.proposalsForProject(projectId);

    return Scaffold(
      appBar: AppBar(title: const Text('Proposals')),
      body: proposals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 50, color: Theme.of(context).hintColor),
                  const SizedBox(height: 16),
                  const Text('No proposals yet'),
                  const SizedBox(height: 8),
                  Text(
                    'Freelancers who bid on this project will appear here',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: proposals.length,
              itemBuilder: (context, i) => _ProposalCard(
                proposal: proposals[i],
                projectOpen: project?.status == ProjectStatus.open,
              ),
            ),
    );
  }
}

class _ProposalCard extends StatelessWidget {
  const _ProposalCard({required this.proposal, required this.projectOpen});

  final Proposal proposal;
  final bool projectOpen;

  Color _statusColor(ProposalStatus s) {
    return switch (s) {
      ProposalStatus.pending => Colors.orange,
      ProposalStatus.accepted => Colors.green,
      ProposalStatus.declined => Colors.red,
      ProposalStatus.withdrawn => Colors.grey,
    };
  }

  Future<void> _accept(BuildContext context) async {
    final data = context.read<DataManager>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hire ${proposal.bidderName}?'),
        content: Text(
          'This accepts their bid of \$${proposal.bidAmount.toInt()}'
          '${proposal.bidType == BudgetType.hourly ? '/hr' : ''}, starts a contract, '
          'and declines all other pending proposals.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hire')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      data.acceptProposal(proposal.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${proposal.bidderName} hired — contract started')),
      );
    } on StateError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final agent = data.agentByUserId(proposal.bidderId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(child: Text(proposal.bidderName.isEmpty ? '?' : proposal.bidderName[0])),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        proposal.bidderName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (agent != null)
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            Text(
                              ' ${agent.rating.toStringAsFixed(1)} (${agent.reviewCount} reviews)',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(proposal.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    proposal.status.label,
                    style: TextStyle(fontSize: 12, color: _statusColor(proposal.status)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '\$${proposal.bidAmount.toInt()}${proposal.bidType == BudgetType.hourly ? '/hr' : ' fixed'}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (proposal.estimatedDays != null) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.schedule, size: 14, color: Theme.of(context).hintColor),
                  Text(' ${proposal.estimatedDays} days', style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(proposal.coverLetter, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                if (agent != null)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => AgentDetailScreen(agent: agent)),
                      );
                    },
                    child: const Text('View Profile'),
                  ),
                const Spacer(),
                if (projectOpen && proposal.status == ProposalStatus.pending) ...[
                  OutlinedButton(
                    onPressed: () => context.read<DataManager>().declineProposal(proposal.id),
                    child: const Text('Decline'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _accept(context),
                    child: const Text('Hire'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
