import 'package:flutter/material.dart';

import '../models/agent.dart';

class AgentCard extends StatelessWidget {
  const AgentCard({super.key, required this.agent, this.width = 320});

  final Agent agent;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Avatar(initial: agent.displayName.isNotEmpty ? agent.displayName[0] : '?'),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                agent.displayName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                            if (agent.isVerified)
                              Icon(Icons.verified, size: 18, color: Colors.blue.shade700),
                          ],
                        ),
                        Text(
                          agent.location ?? 'Remote',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                agent.bio,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: agent.skills.take(3).map((s) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        label: Text(s, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                  const SizedBox(width: 4),
                  Text(
                    agent.rating.toStringAsFixed(1),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    ' (${agent.reviewCount})',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  if (agent.hourlyRate != null)
                    Text(
                      '\$${agent.hourlyRate!.toInt()}/hr',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AgentRow extends StatelessWidget {
  const AgentRow({super.key, required this.agent});

  final Agent agent;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _Avatar(initial: agent.displayName.isNotEmpty ? agent.displayName[0] : '?', size: 48),
      title: Row(
        children: [
          Expanded(child: Text(agent.displayName)),
          if (agent.isVerified) Icon(Icons.verified, size: 16, color: Colors.blue.shade700),
        ],
      ),
      subtitle: Text(
        agent.bio,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: agent.hourlyRate != null
          ? Text('\$${agent.hourlyRate!.toInt()}/hr')
          : null,
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, this.size = 60});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Colors.blue.shade400, Colors.purple.shade400],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial.toUpperCase(),
        style: TextStyle(
          fontSize: size * 0.35,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
