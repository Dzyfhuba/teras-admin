import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-09-employee-crud
// Prompt: Implement employee CRUD UI here only; use the shared model and openapi.yaml.
class EmployeeDataPage extends StatelessWidget {
  const EmployeeDataPage({super.key});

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
                  'Data Guru',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.person_outline),
              title: Text('Area daftar guru dan pegawai'),
              subtitle: Text(
                'Task-09: pencarian, filter, data akun, dan CRUD.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-09-employee-crud
