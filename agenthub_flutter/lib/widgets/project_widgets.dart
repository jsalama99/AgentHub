import 'package:flutter/material.dart';

import '../models/project.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(project.status).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    project.status.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: _statusColor(project.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              project.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: project.requiredSkills.take(4).map((s) {
                return Chip(
                  label: Text(s, style: const TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (project.budget != null)
                  Text(
                    '\$${project.budget!.toInt()}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                  )
                else
                  Text(
                    'Budget: Negotiable',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                const Spacer(),
                if (project.isRemote)
                  Row(
                    children: [
                      Icon(Icons.public, size: 14, color: Theme.of(context).hintColor),
                      const SizedBox(width: 4),
                      Text('Remote', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ProjectStatus s) {
    return switch (s) {
      ProjectStatus.open => Colors.green,
      ProjectStatus.inProgress => Colors.blue,
      ProjectStatus.completed => Colors.grey,
      ProjectStatus.cancelled => Colors.red,
    };
  }
}

class ProjectRow extends StatelessWidget {
  const ProjectRow({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(project.title),
      subtitle: Text(project.description, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (project.budget != null) Text('\$${project.budget!.toInt()}'),
          Text(
            project.status.label,
            style: TextStyle(fontSize: 11, color: _statusColor(project.status)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(ProjectStatus s) {
    return switch (s) {
      ProjectStatus.open => Colors.green,
      ProjectStatus.inProgress => Colors.blue,
      ProjectStatus.completed => Colors.grey,
      ProjectStatus.cancelled => Colors.red,
    };
  }
}
