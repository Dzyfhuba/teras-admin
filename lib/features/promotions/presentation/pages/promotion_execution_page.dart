import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-11-promotion-execution
// Prompt: Implement promotion execution/history/undo UI here only; follow openapi.yaml.
class PromotionExecutionPage extends StatelessWidget {
  const PromotionExecutionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Eksekusi dan Riwayat Kenaikan',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.history),
              title: Text('Area konfirmasi, riwayat, dan undo'),
              subtitle: Text(
                'Task-11: tampilkan hasil server dan batalkan hanya jika diizinkan.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-11-promotion-execution
