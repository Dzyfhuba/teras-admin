import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/students/data/models/student_import_cell_error.dart';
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
  List<StudentImportCellError> _cellErrors = const [];
  String? _requestError;
  bool _isUploading = false;
  bool _hasUploaded = false;

  Future<void> _pickFile(FormFieldState<PlatformFile> field) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.single;
      if (!mounted) {
        return;
      }
      setState(() {
        _selectedFile = file;
        _cellErrors = const [];
        _requestError = null;
        _hasUploaded = false;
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
      _cellErrors = const [];
      _hasUploaded = false;
    });

    try {
      final errors = await _repository.importStudents(_selectedFile!);
      if (!mounted) {
        return;
      }
      setState(() {
        _cellErrors = errors;
        _hasUploaded = true;
      });
    } on StudentImportException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _requestError = error.message;
        _cellErrors = error.cellErrors;
      });
    } on DioException catch (error) {
      if (!mounted) {
        return;
      }
      final responseData = error.response?.data;
      setState(() {
        _requestError = responseData is Map && responseData['message'] is String
            ? responseData['message'] as String
            : error.message ?? 'Upload gagal. Periksa koneksi dan coba lagi.';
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
            ..._cellErrors.map(
              (cellError) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('${cellError.cell}: ${cellError.message}'),
              ),
            ),
          ],
        ),
      );
    }

    if (_cellErrors.isNotEmpty) {
      return _feedbackContainer(
        context,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _cellErrors
              .map(
                (error) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('${error.cell}: ${error.message}'),
                ),
              )
              .toList(),
        ),
      );
    }

    if (_hasUploaded) {
      return _feedbackContainer(
        context,
        child: const Text('Import berhasil tanpa error.'),
      );
    }

    return _feedbackContainer(
      context,
      child: Text(
        'Error validasi dari server akan ditampilkan di sini.',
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
