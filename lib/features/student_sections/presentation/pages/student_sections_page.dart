import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-08-student-section
// Prompt: Implement student-section membership/history UI here only; follow openapi.yaml.
class StudentSectionsPage extends StatelessWidget {
  const StudentSectionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Anggota dan Riwayat Rombel',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.compare_arrows),
              title: Text('Area penempatan siswa'),
              subtitle: Text(
                'Task-08: pasang siswa, lihat riwayat, dan ubah status relasi.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-08-student-section
