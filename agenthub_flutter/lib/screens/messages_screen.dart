import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/message.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';
import '../services/subscription_manager.dart';
import 'chat_screen.dart';
import 'new_message_screen.dart';
import 'subscription_screen.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  String _otherName(DataManager data, Conversation c, String? myId) {
    if (myId == null) return 'Chat';
    final other = c.participant1Id == myId ? c.participant2Id : c.participant1Id;
    for (final a in data.agents) {
      if (a.userId == other) return a.displayName;
    }
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final auth = context.watch<AuthManager>();
    final sub = context.watch<SubscriptionManager>();
    final userId = auth.currentUser?.id;
    final subscription = userId != null ? sub.subscriptionForUser(userId) : null;
    final canMessage = subscription?.canMessageAgents ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          if (canMessage)
            IconButton(
              icon: const Icon(Icons.edit_square),
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const NewMessageScreen(),
                );
              },
            ),
        ],
      ),
      body: !canMessage
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock, size: 50, color: Theme.of(context).hintColor),
                    const SizedBox(height: 16),
                    const Text('Messaging Unavailable', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 8),
                    Text(
                      'Upgrade your subscription to message agents',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const SubscriptionScreen()),
                        );
                      },
                      child: const Text('View Plans'),
                    ),
                  ],
                ),
              ),
            )
          : data.conversations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_bubble_outline, size: 50, color: Theme.of(context).hintColor),
                      const SizedBox(height: 16),
                      const Text('No messages yet'),
                      TextButton(
                        onPressed: () {
                          showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            showDragHandle: true,
                            builder: (_) => const NewMessageScreen(),
                          );
                        },
                        child: const Text('Start New Message'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: data.conversations.length,
                  itemBuilder: (context, i) {
                    final c = data.conversations[i];
                    final name = _otherName(data, c, userId);
                    return Dismissible(
                      key: ValueKey(c.id),
                      background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 16), child: const Icon(Icons.delete, color: Colors.white)),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => data.deleteConversation(c),
                      child: ListTile(
                        title: Text(name),
                        subtitle: Text(c.lastMessage ?? ''),
                        trailing: c.lastMessageTime != null
                            ? Text(
                                TimeOfDay.fromDateTime(c.lastMessageTime!).format(context),
                                style: Theme.of(context).textTheme.bodySmall,
                              )
                            : null,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ChatScreen(conversation: c),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
