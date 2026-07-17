import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';
import 'new_project_screen.dart';
import 'project_detail_screen.dart';
import '../widgets/project_widgets.dart';

class MyProjectsScreen extends StatelessWidget {
  const MyProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    final auth = context.watch<AuthManager>();
    final myId = auth.currentUser?.id;
    final mine = myId == null
        ? <Project>[]
        : data.projects.where((p) => p.clientId == myId).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const NewProjectScreen(),
              );
            },
          ),
        ],
      ),
      body: mine.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.work_outline, size: 50, color: Theme.of(context).hintColor),
                    const SizedBox(height: 16),
                    const Text('No projects yet'),
                    const SizedBox(height: 8),
                    Text(
                      'Create your first project to find AI developers',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: (_) => const NewProjectScreen(),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Create New Project'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              itemCount: mine.length,
              itemBuilder: (context, i) {
                final p = mine[i];
                return InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ProjectDetailScreen(project: p)),
                    );
                  },
                  child: ProjectRow(project: p),
                );
              },
            ),
    );
  }
}
