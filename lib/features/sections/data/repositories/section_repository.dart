import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:teras_admin/features/academic_years/data/models/academic_year.dart';
import 'package:teras_admin/features/employees/data/models/employee.dart';
import 'package:teras_admin/features/sections/data/models/section.dart';

class SectionRepository {
  SectionRepository({Dio? dio})
    : _dio = dio ?? Dio(
        BaseOptions(
          baseUrl: dotenv.get('API_BASE_URL'),
          validateStatus: (status) => status != null,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer ${dotenv.get('API_TOKEN', fallback: '')}',
          },
        ),
      );

  final Dio _dio;
  static const _sectionsPath = '/api/sections';

  Future<List<Section>> getSections({
    int? academicYearId,
    int? grade,
    String? search,
  }) async {
    final response = await _dio.get<Object?>(
      _sectionsPath,
      queryParameters: {
        'per_page': 100,
        if (academicYearId != null) 'academic_year_id': academicYearId,
        if (grade != null) 'grade': grade,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    _check(response);
    final rows = _extractList(response.data);
    return rows.map((e) => Section.fromJson(e)).toList();
  }

  Future<List<AcademicYear>> getAcademicYears() async {
    final response = await _dio.get<Object?>(
      '/api/academic-years',
      queryParameters: {'per_page': 100},
    );
    _check(response);
    return _extractList(response.data)
        .map((e) => AcademicYear.fromJson(e))
        .toList();
  }

  Future<List<Employee>> getAvailableTeachers(int academicYearId) async {
    final response = await _dio.get<Object?>(
      '/api/employees/available-for-homeroom',
      queryParameters: {'academic_year_id': academicYearId},
    );
    _check(response);
    return _extractList(response.data)
        .map((e) => Employee.fromJson(e))
        .toList();
  }

  Future<void> create({
    required int academicYearId,
    required int grade,
    required String name,
    int? waliKelasId,
  }) async {
    final response = await _dio.post<Object?>(_sectionsPath, data: {
      'academic_year_id': academicYearId,
      'grade': grade,
      'name': name,
      'wali_kelas_id': waliKelasId,
    });
    _check(response);
  }

  Future<void> update(
    int id, {
    required int academicYearId,
    required int grade,
    required String name,
    int? waliKelasId,
  }) async {
    final response = await _dio.put<Object?>('$_sectionsPath/$id', data: {
      'academic_year_id': academicYearId,
      'grade': grade,
      'name': name,
      'wali_kelas_id': waliKelasId,
    });
    _check(response);
  }

  Future<void> delete(int id) async {
    final response = await _dio.delete<Object?>('$_sectionsPath/$id');
    _check(response);
  }

  List<Map<String, dynamic>> _extractList(Object? body) {
    dynamic value = body;
    if (value is Map && value.containsKey('data')) value = value['data'];
    if (value is Map && value.containsKey('data')) value = value['data'];
    if (value is! List) {
      throw const FormatException('Format daftar dari API tidak sesuai.');
    }
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  void _check(Response<Object?> response) {
    final code = response.statusCode;
    if (code == null || code < 200 || code >= 300) {
      final body = response.data;
      var message = 'Permintaan gagal (HTTP ${code ?? 'tidak diketahui'}).';
      if (body is Map && body['message'] is String) {
        message = body['message'] as String;
      }
      if (body is Map && body['errors'] is Map) {
        final errors = (body['errors'] as Map).values
            .whereType<List>()
            .expand((e) => e)
            .join('\n');
        if (errors.isNotEmpty) message = '$message\n$errors';
      }
      throw SectionApiException(message);
    }
  }
}

class SectionApiException implements Exception {
  const SectionApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
