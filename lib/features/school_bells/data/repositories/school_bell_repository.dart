// BEGIN TASK task-13-school-bell
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';

class SchoolBellRepository {
  SchoolBellRepository({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: dotenv.get('API_BASE_URL'),
              validateStatus: (status) => status != null,
              headers: {'Authorization': 'Bearer ${dotenv.get('API_TOKEN')}'},
            ),
          );

  static const String _path = '/api/school-bells';

  final Dio _dio;

  Future<List<SchoolBell>> getAll() async {
    final response = await _dio.get<Object?>(_path);
    _checkResponse(response);

    var data = response.data;
    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }
    if (data is! List) {
      throw const FormatException(
        'Respons daftar bel harus berupa array JSON.',
      );
    }

    // debugPrint("Response data: $data[0]"); // Debugging line

    return data.map((item) {
      if (item is! Map) {
        throw const FormatException(
          'Setiap jadwal bel harus berupa object JSON.',
        );
      }
      return SchoolBell.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  Future<void> create(SchoolBellInput bell) async {
    final response = await _dio.post<Object?>(_path, data: bell.toJson());
    _checkResponse(response);
  }

  Future<void> update(int id, SchoolBellInput bell) async {
    final response = await _dio.patch<Object?>(
      '$_path/${Uri.encodeComponent(id.toString())}',
      data: bell.toJson(),
    );
    _checkResponse(response);
  }

  Future<void> delete(int id) async {
    final response = await _dio.delete<Object?>(
      '$_path/${Uri.encodeComponent(id.toString())}',
    );
    _checkResponse(response);
  }

  void _checkResponse(Response<Object?> response) {
    final statusCode = response.statusCode;
    if (statusCode == null || statusCode < 200 || statusCode >= 300) {
      final data = response.data;
      final message = data is Map && data['message'] is String
          ? data['message'] as String
          : 'Permintaan gagal (HTTP ${statusCode ?? 'unknown'}).';
      throw SchoolBellApiException(message);
    }
  }
}

class SchoolBellApiException implements Exception {
  const SchoolBellApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
// END TASK task-13-school-bell
