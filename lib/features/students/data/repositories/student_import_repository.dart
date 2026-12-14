import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:teras_admin/features/students/data/models/student_import_result.dart';

const String _studentImportPath = '/api/students/import';
const int _maxImportFileSize = 10 * 1024 * 1024;

// BEGIN TASK task-05-student-excel-import
class StudentImportException implements Exception {
  const StudentImportException({required this.message});

  final String message;
}

class StudentImportRepository {
  StudentImportRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              // API_BASE_URL adalah origin server, misalnya http://localhost:8000.
              baseUrl: dotenv.get('API_BASE_URL'),
            ),
          );

  final Dio _dio;

  Future<StudentImportResult> importStudents(PlatformFile file) async {
    final bytes = await file.readAsBytes();

    if (bytes.length > _maxImportFileSize) {
      throw const StudentImportException(
        message: 'Ukuran file maksimal 10 MB.',
      );
    }

    if (_dio.options.baseUrl.isEmpty) {
      throw StateError(
        'API_BASE_URL belum diatur. Atur URL server saat API tersedia.',
      );
    }

    final response = await _dio.post<Object?>(
      _studentImportPath,
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: file.name),
      }),
      options: Options(validateStatus: (status) => status != null),
    );

    final statusCode = response.statusCode;
    if (statusCode == null || statusCode < 200 || statusCode >= 300) {
      final responseData = response.data;
      final message = responseData is Map && responseData['message'] is String
          ? responseData['message'] as String
          : 'Upload gagal (HTTP ${statusCode ?? 'unknown'}).';
      throw StudentImportException(
        message: _formatErrorResponse(message, responseData),
      );
    }

    return _parseImportResult(response.data);
  }

  String _formatErrorResponse(String message, Object? responseData) {
    if (responseData is! Map || responseData['errors'] is! Map) {
      return message;
    }

    final details = <String>[];
    final errors = Map<Object?, Object?>.from(responseData['errors'] as Map);
    for (final entry in errors.entries) {
      final field = entry.key.toString();
      final value = entry.value;
      if (value is List) {
        for (final reason in value) {
          details.add('$field: $reason');
        }
      } else if (value is String) {
        details.add('$field: $value');
      }
    }

    return details.isEmpty ? message : '$message\n${details.join('\n')}';
  }

  StudentImportResult _parseImportResult(Object? response) {
    if (response is! Map || response['data'] is! Map) {
      throw const FormatException('Respons import harus berupa object JSON.');
    }
    return StudentImportResult.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }
}
// END TASK task-05-student-excel-import
