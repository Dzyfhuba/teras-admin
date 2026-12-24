import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/user_profile.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/storage/auth_token_storage.dart';
import '../../../shared/data/networking/api_client.dart';

enum SessionState { checking, retry, signedOut, signedIn }

late final AuthController session;

class AuthController extends ChangeNotifier {
  AuthController(this.client, this.storage)
    : auth = AuthRepository(client.dio) {
    client.onUnauthorized = () {
      if (!clearing) clearSession();
    };
  }
  final ApiClient client;
  final AuthTokenStorage storage;
  final AuthRepository auth;
  SessionState state = SessionState.checking;
  UserProfile? user;
  String? message;
  bool clearing = false;
  bool _pendingClear = false;

  void change(SessionState value) {
    state = value;
    notifyListeners();
  }

  Future<void> restore() async {
    if (_pendingClear) return clearSession();
    change(SessionState.checking);
    try {
      client.token = await storage.read();
      if (client.token == null) {
        change(SessionState.signedOut);
        return;
      }
      user = await auth.me();
      change(SessionState.signedIn);
    } catch (_) {
      if (!clearing && state == SessionState.checking) {
        change(SessionState.retry);
      }
    }
  }

  Future<void> login(String email, String password) async {
    final (token, profile) = await auth.login(email, password);
    await storage.save(token);
    client.token = token;
    user = profile;
    message = null;
    change(SessionState.signedIn);
  }

  Future<void> clearSession() async {
    clearing = true;
    _pendingClear = true;
    client.token = null;
    user = null;
    change(SessionState.checking);
    try {
      await storage.clear();
      _pendingClear = false;
      change(SessionState.signedOut);
    } catch (_) {
      message = 'Penyimpanan sesi belum dapat dibersihkan.';
      change(SessionState.retry);
    } finally {
      clearing = false;
    }
  }

  Future<void> logout() async {
    if (state != SessionState.signedIn) return;
    change(SessionState.checking);
    try {
      await auth.logout();
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) {
        message = 'Keluar dari perangkat. Pencabutan sesi di server belum terkonfirmasi.';
      }
    } finally {
      await clearSession();
    }
  }
}
