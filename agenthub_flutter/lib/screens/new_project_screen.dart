import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/project.dart';
import '../services/auth_manager.dart';
import '../services/data_manager.dart';

class NewProjectScreen extends StatefulWidget {
  const NewProjectScreen({super.key});

  @override
  State<NewProjectScreen> createState() => _NewProjectScreenState();
}

class _NewProjectScreenState extends State<NewProjectScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _budget = TextEditingController();
  BudgetType _budgetType = BudgetType.negotiable;
  bool _remote = true;
  final _selectedSkills = <String>{};
  bool _loading = false;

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

  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    void refresh() => setState(() {});
    _title.addListener(refresh);
    _description.addListener(refresh);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    if (_title.text.trim().isEmpty || _description.text.trim().isEmpty) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final auth = context.read<AuthManager>();
    final data = context.read<DataManager>();
    final clientId = auth.currentUser?.id ?? _uuid.v4();
    final budgetVal = double.tryParse(_budget.text.trim());

    final project = Project(
      id: _uuid.v4(),
      clientId: clientId,
      title: _title.text.trim(),
      description: _description.text.trim(),
      requiredSkills: _selectedSkills.toList(),
      budget: budgetVal,
      budgetType: _budgetType,
      status: ProjectStatus.open,
      createdAt: DateTime.now(),
      isRemote: _remote,
    );

    data.addProject(project);
    if (mounted) Navigator.of(context).pop();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) {
        return SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 8,
            bottom: MediaQuery.paddingOf(context).bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  const Spacer(),
                  TextButton(
                    onPressed: _loading || _title.text.isEmpty || _description.text.isEmpty ? null : _post,
                    child: const Text('Post'),
                  ),
                ],
              ),
              Text('New project', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Project title', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _description,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _budget,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Budget amount', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<BudgetType>(
                value: _budgetType,
                decoration: const InputDecoration(labelText: 'Budget type', border: OutlineInputBorder()),
                items: BudgetType.values
                    .map(
                      (b) => DropdownMenuItem(
                        value: b,
                        child: Text(b.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _budgetType = v ?? BudgetType.negotiable),
              ),
              SwitchListTile(
                title: const Text('Remote work'),
                value: _remote,
                onChanged: (v) => setState(() => _remote = v),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Required skills'),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allSkills.map((s) {
                  final on = _selectedSkills.contains(s);
                  return FilterChip(
                    label: Text(s),
                    selected: on,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _selectedSkills.add(s);
                      } else {
                        _selectedSkills.remove(s);
                      }
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _post,
                child: _loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Create project'),
              ),
            ],
          ),
        );
      },
    );
  }
}
