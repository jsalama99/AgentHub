import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/agent.dart';
import '../services/data_manager.dart';
import '../widgets/agent_widgets.dart';
import 'agent_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _search = TextEditingController();
  final _selectedSkills = <String>[];

  static const _allSkills = [
    'Python',
    'JavaScript',
    'TensorFlow',
    'PyTorch',
    'OpenAI API',
    'NLP',
    'Computer Vision',
    'React',
    'Node.js',
    'LangChain',
    'Automation',
    'RPA',
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Agent> _filtered(DataManager data) {
    return data.searchAgents(query: _search.text, skills: _selectedSkills);
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DataManager>();

    return Scaffold(
      appBar: AppBar(title: const Text('Search Agents')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      hintText: 'Search agents...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => _showFilters(context),
                  icon: const Icon(Icons.tune),
                ),
              ],
            ),
          ),
          if (_selectedSkills.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _selectedSkills.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final s = _selectedSkills[i];
                  return InputChip(
                    label: Text(s),
                    onDeleted: () => setState(() => _selectedSkills.remove(s)),
                  );
                },
              ),
            ),
          Expanded(
            child: Builder(
              builder: (context) {
                final agents = _filtered(data);
                if (agents.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search, size: 50, color: Theme.of(context).hintColor),
                        const SizedBox(height: 8),
                        const Text('No agents found'),
                        Text(
                          'Try adjusting your search or filters',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: agents.length,
                  itemBuilder: (context, i) {
                    final agent = agents[i];
                    return InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AgentDetailScreen(agent: agent),
                          ),
                        );
                      },
                      child: AgentRow(agent: agent),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showFilters(BuildContext context) async {
    final temp = Set<String>.from(_selectedSkills);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Skills', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allSkills.map((s) {
                      final selected = temp.contains(s);
                      return FilterChip(
                        label: Text(s),
                        selected: selected,
                        onSelected: (v) {
                          setModal(() {
                            if (v) {
                              temp.add(s);
                            } else {
                              temp.remove(s);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _selectedSkills
                          ..clear()
                          ..addAll(temp);
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Apply'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
