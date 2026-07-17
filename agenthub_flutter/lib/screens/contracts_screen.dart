import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/contract.dart';
import '../models/project.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';
import 'contract_detail_screen.dart';

/// Client tab listing their contracts.
class ContractsScreen extends StatelessWidget {
  const ContractsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contracts')),
      body: const ContractListView(),
    );
  }
}

/// Contracts for the signed-in user (either side), reused by client and
/// developer navigation.
class ContractListView extends StatelessWidget {
  const ContractListView({super.key});

  Color _statusColor(ContractStatus s) {
    return switch (s) {
      ContractStatus.active => Colors.blue,
      ContractStatus.completed => Colors.green,
      ContractStatus.cancelled => Colors.red,
    };
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final myId = context.watch<AuthManager>().currentUser?.id;
    final contracts = myId == null ? <Contract>[] : data.contractsForUser(myId);

    if (contracts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 50, color: Theme.of(context).hintColor),
            const SizedBox(height: 16),
            const Text('No contracts yet'),
            const SizedBox(height: 8),
            Text(
              'Contracts appear here once a proposal is accepted',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: contracts.length,
      itemBuilder: (context, i) {
        final c = contracts[i];
        final isClient = c.clientId == myId;
        return ListTile(
          leading: Icon(
            c.status == ContractStatus.active ? Icons.assignment : Icons.assignment_turned_in,
            color: _statusColor(c.status),
          ),
          title: Text(c.projectTitle),
          subtitle: Text(isClient ? 'With ${c.freelancerName}' : 'As freelancer'),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('\$${c.amount.toInt()}${c.bidType == BudgetType.hourly ? '/hr' : ''}'),
              Text(
                c.status.label,
                style: TextStyle(fontSize: 11, color: _statusColor(c.status)),
              ),
            ],
          ),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => ContractDetailScreen(contractId: c.id)),
            );
          },
        );
      },
    );
  }
}
