// BEGIN TASK task-05-student-excel-import
// Prompt: Implement UI import dan ringkasan hasil di dialog ini saja; ikuti openapi.yaml.
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/students/data/models/student_import_result.dart';
import 'package:teras_admin/features/students/data/repositories/student_import_repository.dart';

class ImportStudentsDialog extends StatefulWidget {
  const ImportStudentsDialog({super.key});

  @override
  State<ImportStudentsDialog> createState() => _ImportStudentsDialogState();
}

class _ImportStudentsDialogState extends State<ImportStudentsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _repository = StudentImportRepository();

  PlatformFile? _selectedFile;
  StudentImportResult? _importResult;
  String? _requestError;
  bool _isUploading = false;

  Future<void> _pickFile(FormFieldState<PlatformFile> field) async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
      );
      if (file == null) {
        return;
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _selectedFile = file;
        _importResult = null;
        _requestError = null;
      });
      field.didChange(file);
    } on PlatformException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _requestError =
            'File tidak dapat dipilih: ${error.message ?? error.code}';
      });
    }
  }

  Future<void> _upload() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isUploading = true;
      _requestError = null;
      _importResult = null;
    });

    try {
      final result = await _repository.importStudents(_selectedFile!);
      if (!mounted) {
        return;
      }
      setState(() {
        _importResult = result;
      });
    } on StudentImportException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _requestError = error.message;
      });
    } on DioException catch (error) {
      if (!mounted) {
        return;
      }
      final responseData = error.response?.data;
      setState(() {
        if (responseData is Map && responseData['message'] is String) {
          final message = responseData['message'] as String;
          final errors = responseData['errors'];
          if (errors is Map) {
            final details = <String>[];
            for (final entry in errors.entries) {
              final value = entry.value;
              if (value is List) {
                for (final reason in value) {
                  details.add('${entry.key}: $reason');
                }
              } else if (value is String) {
                details.add('${entry.key}: $value');
              }
            }
            _requestError = details.isEmpty
                ? message
                : '$message\n${details.join('\n')}';
          } else {
            _requestError = message;
          }
        } else {
          _requestError = switch (error.type) {
            DioExceptionType.connectionTimeout ||
            DioExceptionType.connectionError =>
              'Tidak dapat terhubung ke server. Pastikan backend berjalan '
                  'dan periksa API_BASE_URL.',
            DioExceptionType.sendTimeout =>
              'Pengiriman file melebihi batas waktu. Periksa koneksi.',
            DioExceptionType.receiveTimeout =>
              'Server belum mengirim hasil import. Periksa data siswa '
                  'sebelum mengunggah ulang.',
            _ =>
              error.message ?? 'Upload gagal. Periksa koneksi dan coba lagi.',
          };
        }
      });
    } on FormatException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _requestError = error.message;
      });
    } on StateError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _requestError = error.message;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import Data Siswa'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FormField<PlatformFile>(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (file) =>
                      file == null ? 'Pilih file .xlsx terlebih dahulu.' : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isUploading ? null : () => _pickFile(field),
                        icon: const Icon(Icons.attach_file),
                        label: const Text('Pilih file .xlsx'),
                      ),
                      if (_selectedFile != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(_selectedFile!.name),
                        ),
                      if (field.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            field.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Hasil import',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                _buildImportFeedback(context),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isUploading ? null : _upload,
          child: _isUploading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Upload'),
        ),
      ],
    );
  }

  Widget _buildImportFeedback(BuildContext context) {
    if (_requestError case final error?) {
      return _feedbackContainer(
        context,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ),
      );
    }

    if (_importResult case final result?) {
      return _feedbackContainer(
        context,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Berhasil diimpor: ${result.imported}\n'
              'Dilewati: ${result.skipped}\n'
              'Gagal: ${result.failed}',
            ),
            ...result.errors.map(
              (error) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${error.sheet}, baris ${error.row}: ${error.reason}',
                ),
              ),
            ),
          ],
        ),
      );
    }

    return _feedbackContainer(
      context,
      child: Text(
        'Belum ada hasil import.',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  Widget _feedbackContainer(BuildContext context, {required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}
// END TASK task-05-student-excel-import
