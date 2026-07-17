import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/data_manager.dart';
import 'new_project_screen.dart';
import 'project_detail_screen.dart';
import '../widgets/project_widgets.dart';

/// Mirrors Swift [ProjectsView] ("See all" open projects).
class ProjectsListScreen extends StatelessWidget {
  const ProjectsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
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
      body: ListView.builder(
        itemCount: data.projects.length,
        itemBuilder: (context, i) {
          final p = data.projects[i];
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
