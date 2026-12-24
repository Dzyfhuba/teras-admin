import 'package:dio/dio.dart';

class ApiClient {
  ApiClient(String origin)
    : dio = Dio(
        BaseOptions(
          baseUrl: origin,
          connectTimeout: const Duration(seconds: 12),
          receiveTimeout: const Duration(seconds: 30),
          followRedirects: false,
          headers: {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (token != null &&
              options.uri.origin == Uri.parse(origin).origin &&
              options.path != '/api/login') {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          checkSession(response);
          handler.next(response);
        },
        onError: (error, handler) {
          checkSession(error.response);
          handler.next(error);
        },
      ),
    );
  }
  final Dio dio;
  String? token;
  void Function()? onUnauthorized;
  void checkSession(Response? response) {
    if (token != null &&
        response?.statusCode == 401 &&
        response?.requestOptions.headers['Authorization'] == 'Bearer $token' &&
        response?.requestOptions.path != '/api/logout') {
      onUnauthorized?.call();
    }
  }
}
