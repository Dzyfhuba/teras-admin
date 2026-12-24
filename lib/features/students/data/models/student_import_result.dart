import 'package:teras_admin/features/students/data/models/student_import_cell_error.dart';

// BEGIN TASK task-05-student-excel-import
class StudentImportResult {
  const StudentImportResult({
    required this.imported,
    required this.skipped,
    required this.failed,
    required this.errors,
  });

  final int imported;
  final int skipped;
  final int failed;
  final List<StudentImportCellError> errors;

  factory StudentImportResult.fromJson(Map<String, dynamic> json) {
    final imported = json['imported'] ?? json['succeeded'];
    final skipped = json['skipped'];
    final failed = json['failed'];
    final rawErrors = json['errors'] ?? const [];

    if (imported is! num ||
        skipped is! num ||
        failed is! num ||
        rawErrors is! List) {
      throw const FormatException('Ringkasan import tidak sesuai kontrak API.');
    }

    return StudentImportResult(
      imported: imported.toInt(),
      skipped: skipped.toInt(),
      failed: failed.toInt(),
      errors: rawErrors.map((error) {
        if (error is! Map ||
            error['sheet'] is! String ||
            error['row'] is! num) {
          throw const FormatException(
            'Detail error import tidak sesuai kontrak API.',
          );
        }

        final reason = error['reason'];
        final fieldErrors = error['errors'];
        final formattedReason = reason is String
            ? reason
            : fieldErrors is Map
            ? _formatFieldErrors(fieldErrors)
            : null;
        if (formattedReason == null || formattedReason.isEmpty) {
          throw const FormatException(
            'Detail error import tidak sesuai kontrak API.',
          );
        }

        return StudentImportCellError(
          sheet: error['sheet'] as String,
          row: (error['row'] as num).toInt(),
          reason: formattedReason,
        );
      }).toList(),
    );
  }

  static String _formatFieldErrors(Map errors) => errors.entries
      .map((entry) {
        final messages = entry.value;
        final text = messages is List ? messages.join(', ') : '$messages';
        return '${entry.key}: $text';
      })
      .join('\n');
}
// END TASK task-05-student-excel-import
