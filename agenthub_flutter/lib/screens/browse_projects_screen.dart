import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../services/data_manager.dart';
import 'project_detail_screen.dart';
import '../widgets/project_widgets.dart';

class BrowseProjectsScreen extends StatefulWidget {
  const BrowseProjectsScreen({super.key});

  @override
  State<BrowseProjectsScreen> createState() => _BrowseProjectsScreenState();
}

class _BrowseProjectsScreenState extends State<BrowseProjectsScreen> {
  final _search = TextEditingController();
  String? _skillFilter;

  static const _filters = ['All', 'Python', 'JavaScript', 'TensorFlow', 'OpenAI API', 'NLP', 'Automation'];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();
    var list = data.projects.where((p) => p.status == ProjectStatus.open).toList();
    if (_search.text.isNotEmpty) {
      final q = _search.text.toLowerCase();
      list = list
          .where(
            (p) => p.title.toLowerCase().contains(q) || p.description.toLowerCase().contains(q),
          )
          .toList();
    }
    if (_skillFilter != null && _skillFilter != 'All') {
      final s = _skillFilter!;
      list = list.where((p) => p.requiredSkills.contains(s)).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Browse Projects')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _search,
              decoration: const InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final skill = _filters[i];
                final selected = _skillFilter == skill || (skill == 'All' && _skillFilter == null);
                return FilterChip(
                  label: Text(skill),
                  selected: selected,
                  onSelected: (on) {
                    setState(() {
                      if (skill == 'All') {
                        _skillFilter = null;
                      } else if (on) {
                        _skillFilter = skill;
                      } else {
                        _skillFilter = null;
                      }
                    });
                  },
                );
              },
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No projects found'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final p = list[i];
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
          ),
        ],
      ),
    );
  }
}
