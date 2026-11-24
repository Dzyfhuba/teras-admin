import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:teras_admin/features/students/data/models/student_import_cell_error.dart';

// Sesuaikan path ini dengan endpoint import dari server.
const String _studentImportPath = '/students/import';

class StudentImportException implements Exception {
  const StudentImportException({required this.message, this.cellErrors = const []});

  final String message;
  final List<StudentImportCellError> cellErrors;
}

class StudentImportRepository {
  StudentImportRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              // Atur melalui --dart-define=API_BASE_URL=https://server/api.
              baseUrl: dotenv.get('API_BASE_URL'),
            ),
          );

  final Dio _dio;

  Future<List<StudentImportCellError>> importStudents(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes == null) {
      throw StateError('File tidak dapat dibaca. Silakan pilih ulang file.');
    }

    if (_dio.options.baseUrl.isEmpty) {
      throw StateError('API_BASE_URL belum diatur. Atur URL server saat API tersedia.');
    }

    final response = await _dio.post<Object?>(
      _studentImportPath,
      data: FormData.fromMap({
        // Sesuaikan nama field multipart ini dengan kontrak API.
        'file': MultipartFile.fromBytes(bytes, filename: file.name),
      }),
      options: Options(validateStatus: (status) => status != null),
    );

    final errors = _parseCellErrors(response.data);
    final statusCode = response.statusCode;
    if (statusCode == null || statusCode < 200 || statusCode >= 300) {
      final responseData = response.data;
      final message = responseData is Map && responseData['message'] is String
          ? responseData['message'] as String
          : 'Upload gagal (HTTP ${statusCode ?? 'unknown'}).';
      throw StudentImportException(message: message, cellErrors: errors);
    }

    return errors;
  }

  List<StudentImportCellError> _parseCellErrors(Object? data) {
    // Sesuaikan pemetaan ini dengan format respons error dari server.
    if (data == null) {
      return const [];
    }
    if (data is! Map) {
      throw const FormatException('Respons import harus berupa object JSON.');
    }

    final rawErrors = data['errors'];
    if (rawErrors == null) {
      return const [];
    }
    if (rawErrors is! List) {
      throw const FormatException('Field "errors" harus berupa array.');
    }

    return rawErrors.map((error) {
      if (error is! Map || error['cell'] is! String || error['message'] is! String) {
        throw const FormatException('Setiap error harus memiliki field "cell" dan "message".');
      }

      return StudentImportCellError(cell: error['cell'] as String, message: error['message'] as String);
    }).toList();
  }
}
