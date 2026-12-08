import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-07-section-crud
// Prompt: Implement section CRUD UI here only; use the shared models and openapi.yaml.
class SectionDataPage extends StatelessWidget {
  const SectionDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Rombel',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.add),
                label: const Text('Tambah rombel'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.groups_outlined),
              title: Text('Area daftar rombel'),
              subtitle: Text(
                'Task-07: filter tahun ajaran/tingkat dan kelola wali kelas.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-07-section-crud
