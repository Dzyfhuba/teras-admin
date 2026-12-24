import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:teras_admin/features/auth/presentation/controllers/auth_controller.dart';
import 'package:teras_admin/features/students/data/models/student_import_result.dart';

const String _studentImportPath = '/api/students/import';

// BEGIN TASK task-05-student-excel-import
class StudentImportException implements Exception {
  const StudentImportException({required this.message});

  final String message;
}

class StudentImportRepository {
  StudentImportRepository({Dio? dio}) : _dio = dio ?? session.client.dio;

  final Dio _dio;

  Future<StudentImportResult> importStudents(PlatformFile file) async {
    final bytes = await file.readAsBytes();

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
      throw StudentImportException(message: message);
    }

    return _parseImportResult(response.data);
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
