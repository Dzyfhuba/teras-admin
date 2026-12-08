// BEGIN TASK task-04-student-crud
// Prompt: Implement CRUD siswa di widget ini saja; gunakan model dan openapi.yaml.
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/students/presentation/widgets/import_students_dialog.dart';

class StudentDataPage extends StatelessWidget {
  const StudentDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Data Siswa',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => const ImportStudentsDialog(),
                ),
                icon: const Icon(Icons.upload_file),
                label: const Text('Import'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
// END TASK task-04-student-crud
