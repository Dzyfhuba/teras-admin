import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-03-academic-year
// Prompt: Implement the complete academic-year UI here only; follow openapi.yaml.
class AcademicYearsPage extends StatelessWidget {
  const AcademicYearsPage({super.key});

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
                  'Tahun Ajaran',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.calendar_month_outlined),
              title: Text('Area daftar tahun ajaran'),
              subtitle: Text(
                'Task-03: daftar, filter, form, aktivasi, dan penghapusan.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-03-academic-year
