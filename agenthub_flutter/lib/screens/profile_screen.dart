import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/subscription.dart';
import '../models/user.dart';
import '../services/auth_manager.dart';
import '../services/subscription_manager.dart';
import 'agent_profile_edit_screen.dart';
import 'settings_screen.dart';
import 'subscription_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _userTypeLabel(UserType? t) {
    if (t == null) return '';
    return switch (t) {
      UserType.developer => 'Developer',
      UserType.client => 'Client',
      UserType.both => 'Both',
    };
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthManager>();
    final sub = context.watch<SubscriptionManager>();
    final user = auth.currentUser;
    final subRow = user != null ? sub.subscriptionForUser(user.id) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.purple.shade400],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    (user?.name.isNotEmpty == true ? user!.name[0] : 'U').toUpperCase(),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'User', style: Theme.of(context).textTheme.titleLarge),
                      Text(user?.email ?? '', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Chip(
                        label: Text(_userTypeLabel(user?.userType)),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Subscription'),
            subtitle: Text(subRow != null ? '${subRow.tier.name} plan' : 'Free'),
            trailing: subRow?.tier == SubscriptionTier.free ? const Text('Upgrade') : null,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()),
              );
            },
          ),
          const ListTile(title: Text('Current Role')),
          ListTile(
            leading: Icon(auth.selectedRole == UserRole.hiring ? Icons.work : Icons.build),
            title: Text(auth.selectedRole == UserRole.hiring ? 'Hiring' : 'AI Developer'),
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: Text(
              'Switch to ${auth.selectedRole == UserRole.hiring ? 'Developer' : 'Hiring'} mode',
            ),
            onTap: () => auth.switchRole(),
          ),
          if (user?.userType == UserType.developer || user?.userType == UserType.both)
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Edit Agent Profile'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const AgentProfileEditScreen()),
                );
              },
            ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          ListTile(
            title: const Center(child: Text('Sign Out', style: TextStyle(color: Colors.red))),
            onTap: () => auth.signOut(),
          ),
        ],
      ),
    );
  }
}
