import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../services/auth_manager.dart';
import '../services/subscription_manager.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  SubscriptionTier _selected = SubscriptionTier.free;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sub = context.read<SubscriptionManager>().currentSubscription;
      if (sub != null) setState(() => _selected = sub.tier);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionManager>();
    final auth = context.watch<AuthManager>();
    final userId = auth.currentUser?.id;
    final current = userId != null ? sub.subscriptionForUser(userId) : null;

    final tiers = SubscriptionTier.values;

    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Choose Your Plan', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          if (current != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Text('Current plan: '),
                    Text(
                      current.tier.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          ...tiers.map((t) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TierCard(
                tier: t,
                selected: _selected == t,
                isCurrent: current?.tier == t,
                onTap: () => setState(() => _selected = t),
              ),
            );
          }),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: sub.isLoading || userId == null || _selected == current?.tier
                ? null
                : () async {
                    await sub.upgradeToTier(_selected, userId);
                    if (context.mounted) {
                      showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Success'),
                          content: Text('Your subscription is now ${_selected.name}.'),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                Navigator.pop(context);
                              },
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
            child: sub.isLoading
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text('Upgrade to ${_selected.name}'),
          ),
        ],
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.selected,
    required this.isCurrent,
    required this.onTap,
  });

  final SubscriptionTier tier;
  final bool selected;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: selected ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? Colors.blue : Colors.transparent, width: 2),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(tier.name),
        subtitle: Text(_blurb(tier)),
        trailing: isCurrent ? const Chip(label: Text('Current')) : null,
      ),
    );
  }

  String _blurb(SubscriptionTier t) {
    return switch (t) {
      SubscriptionTier.free => 'Limited projects and profile views',
      SubscriptionTier.basic => 'More projects and messaging',
      SubscriptionTier.professional => 'For growing teams',
      SubscriptionTier.enterprise => 'Unlimited scale',
    };
  }
}
