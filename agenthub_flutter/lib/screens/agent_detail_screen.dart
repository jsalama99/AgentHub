import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/agent.dart';
import '../services/auth_manager.dart';
import '../services/subscription_manager.dart';
import 'subscription_screen.dart';

class AgentDetailScreen extends StatelessWidget {
  const AgentDetailScreen({super.key, required this.agent});

  final Agent agent;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthManager>();
    final sub = context.watch<SubscriptionManager>();
    final uid = auth.currentUser?.id ?? '';
    final subscription = sub.subscriptionForUser(uid);

    return Scaffold(
      appBar: AppBar(title: Text(agent.displayName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Column(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade400, Colors.purple.shade400],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  agent.displayName.isNotEmpty ? agent.displayName[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(agent.displayName, style: Theme.of(context).textTheme.headlineSmall),
                  if (agent.isVerified) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.verified, color: Colors.blue.shade700),
                  ],
                ],
              ),
              if (agent.location != null)
                Text(agent.location!, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat(label: 'Rating', value: agent.rating.toStringAsFixed(1)),
                  _Stat(label: 'Projects', value: '${agent.completedProjects}'),
                  _Stat(label: 'Years', value: '${agent.experience}+'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('About', style: Theme.of(context).textTheme.titleMedium),
          Text(agent.bio, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          Text('Skills', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: agent.skills
                .map(
                  (s) => Chip(label: Text(s)),
                )
                .toList(),
          ),
          const SizedBox(height: 24),
          if (subscription.canMessageAgents)
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.message),
              label: const Text('Message'),
            )
          else
            Column(
              children: [
                Text(
                  'Upgrade to message this agent',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()),
                    );
                  },
                  child: const Text('View plans'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
