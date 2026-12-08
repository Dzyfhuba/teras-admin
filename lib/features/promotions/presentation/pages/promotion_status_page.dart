import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-10-promotion-status
// Prompt: Implement promotion preview/status selection UI here only; follow openapi.yaml.
class PromotionStatusPage extends StatelessWidget {
  const PromotionStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview Kenaikan dan Status Siswa',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.trending_up),
              title: Text('Area pemilihan tahun/rombel dan preview'),
              subtitle: Text(
                'Task-10: tentukan status per siswa sebelum eksekusi.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-10-promotion-status
