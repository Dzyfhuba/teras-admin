import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-12-daily-notes
// Prompt: Implement daily-note list/filter/form UI here only; use the model and openapi.yaml.
class DailyNotesPage extends StatelessWidget {
  const DailyNotesPage({super.key});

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
                  'Catatan Harian',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(Icons.add),
                label: const Text('Buat catatan'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.note_alt_outlined),
              title: Text('Area daftar catatan'),
              subtitle: Text(
                'Task-12: filter tanggal, siswa, rombel, guru, kategori, dan status.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-12-daily-notes
