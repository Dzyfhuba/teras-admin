import 'package:material_ui/material_ui.dart';

// BEGIN TASK task-06-excel-template
// Prompt: Implement template download UI here only; follow openapi.yaml.
class StudentImportTemplatePage extends StatelessWidget {
  const StudentImportTemplatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Template Import Excel',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.description_outlined),
              title: Text('Template siswa'),
              subtitle: Text(
                'Workbook berisi sheet rombel dan heading sesuai kontrak API.',
              ),
              trailing: Icon(Icons.download_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
// END TASK task-06-excel-template
