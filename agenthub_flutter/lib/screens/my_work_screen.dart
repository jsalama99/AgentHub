import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../models/proposal.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';
import 'contracts_screen.dart';
import 'project_detail_screen.dart';

/// Developer tab: their proposals and contracts in one place.
class MyWorkScreen extends StatefulWidget {
  const MyWorkScreen({super.key});

  @override
  State<MyWorkScreen> createState() => _MyWorkScreenState();
}

enum _Section { proposals, contracts }

class _MyWorkScreenState extends State<MyWorkScreen> {
  _Section _section = _Section.proposals;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Work')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<_Section>(
              segments: const [
                ButtonSegment(value: _Section.proposals, label: Text('Proposals')),
                ButtonSegment(value: _Section.contracts, label: Text('Contracts')),
              ],
              selected: {_section},
              onSelectionChanged: (s) => setState(() => _section = s.first),
            ),
          ),
          Expanded(
            child: _section == _Section.proposals ? const _MyProposalsList() : const ContractListView(),
          ),
        ],
      ),
    );
  }
}

class _MyProposalsList extends StatelessWidget {
  const _MyProposalsList();

  Color _statusColor(ProposalStatus s) {
    return switch (s) {
      ProposalStatus.pending => Colors.orange,
      ProposalStatus.accepted => Colors.green,
      ProposalStatus.declined => Colors.red,
      ProposalStatus.withdrawn => Colors.grey,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final myId = context.watch<AuthManager>().currentUser?.id;
    final proposals = myId == null ? <Proposal>[] : data.proposalsByBidder(myId);

    if (proposals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.send_outlined, size: 50, color: Theme.of(context).hintColor),
            const SizedBox(height: 16),
            const Text('No proposals yet'),
            const SizedBox(height: 8),
            Text(
              'Browse open projects and place your first bid',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: proposals.length,
      itemBuilder: (context, i) {
        final p = proposals[i];
        final project = data.projectById(p.projectId);
        return ListTile(
          title: Text(project?.title ?? 'Project'),
          subtitle: Text(
            '\$${p.bidAmount.toInt()}${p.bidType == BudgetType.hourly ? '/hr' : ' fixed'}'
            '${p.estimatedDays != null ? ' · ${p.estimatedDays} days' : ''}',
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(p.status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  p.status.label,
                  style: TextStyle(fontSize: 12, color: _statusColor(p.status)),
                ),
              ),
              if (p.status == ProposalStatus.pending)
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'withdraw') context.read<DataManager>().withdrawProposal(p.id);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'withdraw', child: Text('Withdraw')),
                  ],
                ),
            ],
          ),
          onTap: project == null
              ? null
              : () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => ProjectDetailScreen(project: project)),
                  );
                },
        );
      },
    );
  }
}
