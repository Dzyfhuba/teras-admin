import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:teras_admin/features/students/data/models/student_import_result.dart';

const String _studentImportPath = '/api/students/import';
const int _maxImportFileSize = 10 * 1024 * 1024;
const Duration _importPollInterval = Duration(seconds: 2);
const Duration _importPollingTimeout = Duration(minutes: 10);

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
              connectTimeout: const Duration(seconds: 10),
              sendTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(minutes: 2),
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

    if (statusCode == 202) {
      final statusUrl = _readStatusUrl(response.data);
      return _waitForImport(statusUrl);
    }

    return _parseImportResult(response.data);
  }

  Future<StudentImportResult> _waitForImport(String statusUrl) async {
    final statusUri = _resolveStatusUri(statusUrl);
    final stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < _importPollingTimeout) {
      await Future<void>.delayed(_importPollInterval);
      final response = await _dio.getUri<Object?>(
        statusUri,
        options: Options(validateStatus: (status) => status != null),
      );
      final statusCode = response.statusCode;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        final data = response.data;
        final message = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Gagal memeriksa status import (HTTP ${statusCode ?? 'unknown'}).';
        throw StudentImportException(
          message: _formatErrorResponse(message, data),
        );
      }

      final data = _readData(response.data);
      final status = data['status'];
      if (status is! String) {
        throw const FormatException(
          'Status proses import tidak sesuai kontrak API.',
        );
      }

      switch (status.toLowerCase()) {
        case 'completed':
          final summary = data['summary'];
          if (summary is! Map) {
            throw const FormatException(
              'Ringkasan hasil import tidak ditemukan.',
            );
          }
          return StudentImportResult.fromJson(
            Map<String, dynamic>.from(summary),
          );
        case 'failed':
          throw StudentImportException(
            message: _formatStatusError(data['error']),
          );
        case 'pending':
        case 'queued':
        case 'processing':
        case 'in_progress':
        default:
          break;
      }
    }

    throw const StudentImportException(
      message: 'Proses import belum selesai setelah 10 menit. Periksa status di server sebelum mencoba ulang.',
    );
  }

  String _readStatusUrl(Object? response) {
    final data = _readData(response);
    final statusUrl = data['status_url'];
    if (statusUrl is! String || statusUrl.trim().isEmpty) {
      throw const FormatException('URL status proses import tidak ditemukan.');
    }
    return statusUrl;
  }

  Map<String, dynamic> _readData(Object? response) {
    if (response is! Map || response['data'] is! Map) {
      throw const FormatException('Respons import harus berupa object JSON.');
    }
    return Map<String, dynamic>.from(response['data'] as Map);
  }

  Uri _resolveStatusUri(String statusUrl) {
    final baseUri = Uri.parse(_dio.options.baseUrl);
    final uri = baseUri.resolve(statusUrl);
    if (uri.scheme != baseUri.scheme ||
        uri.host != baseUri.host ||
        uri.port != baseUri.port) {
      throw const FormatException(
        'URL status import harus berasal dari server API yang sama.',
      );
    }
    return uri;
  }

  String _formatStatusError(Object? error) {
    if (error is String && error.isNotEmpty) {
      return error;
    }
    if (error is Map) {
      final message = error['message'];
      if (message is String && message.isNotEmpty) {
        return _formatErrorResponse(message, error);
      }
      return _formatErrorResponse('Import gagal.', {'errors': error});
    }
    return 'Import gagal. Server tidak menyertakan detail error.';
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
    return StudentImportResult.fromJson(_readData(response));
  }
}
// END TASK task-05-student-excel-import
