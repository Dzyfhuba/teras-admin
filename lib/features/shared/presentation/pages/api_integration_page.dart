import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-14-testing-integration
// Prompt: Implement the API integration status panel here only; do not fake checks or mutate data.
class ApiIntegrationPage extends StatelessWidget {
  const ApiIntegrationPage({super.key, this.results = const {}});

  final Map<String, bool> results;

  static const _modules = [
    'Autentikasi',
    'Tahun ajaran',
    'Siswa dan import',
    'Rombel dan relasi siswa',
    'Guru',
    'Promosi',
    'Catatan harian',
    'Bel sekolah',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pemeriksaan Integrasi API',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          ..._modules.map((module) {
            final result = results[module];
            return Card(
              child: ListTile(
                leading: Icon(
                  result == null
                      ? Icons.hourglass_empty
                      : result
                      ? Icons.check_circle_outline
                      : Icons.error_outline,
                ),
                title: Text(module),
                subtitle: Text(
                  result == null
                      ? 'Belum diperiksa'
                      : result
                      ? 'Lulus'
                      : 'Perlu diperbaiki',
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
// END TASK task-14-testing-integration
