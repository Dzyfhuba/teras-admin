import 'package:dio/dio.dart';

import '../models/user_profile.dart';

class AuthRepository {
  AuthRepository(this.dio);
  final Dio dio;
  Future<(String, UserProfile)> login(String email, String password) async {
    final response = await dio.post(
      '/api/login',
      data: {'email': email, 'password': password},
    );
    final data = response.data['data'];
    return (data['token'] as String, UserProfile.fromJson(data['user']));
  }

  Future<UserProfile> me() async =>
      UserProfile.fromJson((await dio.get('/api/me')).data['data']);
  Future<void> logout() async {
    await dio.post('/api/logout');
  }
}
