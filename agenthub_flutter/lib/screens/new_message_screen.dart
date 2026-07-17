import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/message.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';

/// Picker + compose flow aligned with Swift [NewMessageView] / [MessageComposeView].
class NewMessageScreen extends StatefulWidget {
  const NewMessageScreen({super.key});

  @override
  State<NewMessageScreen> createState() => _NewMessageScreenState();
}

class _NewMessageScreenState extends State<NewMessageScreen> {
  final _search = TextEditingController();
  final _uuid = const Uuid();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final agents = _search.text.isEmpty
        ? data.agents
        : data.agents.where((a) {
            final q = _search.text.toLowerCase();
            return a.displayName.toLowerCase().contains(q) || a.bio.toLowerCase().contains(q);
          }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Search agents...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: agents.length,
                itemBuilder: (context, i) {
                  final agent = agents[i];
                  return ListTile(
                    leading: CircleAvatar(child: Text(agent.displayName.isNotEmpty ? agent.displayName[0] : '?')),
                    title: Text(agent.displayName),
                    subtitle: Text(agent.bio, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (ctx) => _MessageComposePage(
                            recipientId: agent.userId,
                            recipientName: agent.displayName,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MessageComposePage extends StatefulWidget {
  const _MessageComposePage({
    required this.recipientId,
    required this.recipientName,
  });

  final String recipientId;
  final String recipientName;

  @override
  State<_MessageComposePage> createState() => _MessageComposePageState();
}

class _MessageComposePageState extends State<_MessageComposePage> {
  final _text = TextEditingController();
  bool _sending = false;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final content = _text.text.trim();
    if (content.isEmpty || _sending) return;
    setState(() => _sending = true);
    final data = context.read<DataManager>();
    final auth = context.read<AuthManager>();
    final myId = auth.currentUser?.id ?? _uuid.v4();

    try {
      final conv = await data.createOrUpdateConversation(
        participant1Id: myId,
        participant2Id: widget.recipientId,
        lastMessage: content,
      );
      final message = Message(
        id: _uuid.v4(),
        conversationId: conv.id,
        senderId: myId,
        content: content,
        timestamp: DateTime.now(),
      );
      await data.sendMessage(message);
      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        title: const Text('New Message'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  child: Text(
                    widget.recipientName.isNotEmpty ? widget.recipientName[0] : '?',
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.recipientName, style: Theme.of(context).textTheme.titleMedium),
                      Text('Send a message', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            TextField(
              controller: _text,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Your message...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _sending || _text.text.trim().isEmpty ? null : _send,
              child: _sending
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Send Message'),
            ),
          ],
        ),
      ),
    );
  }
}
