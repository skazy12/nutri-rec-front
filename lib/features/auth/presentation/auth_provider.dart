import 'package:flutter/material.dart';
import '../data/auth_repository.dart';
import '../../../core/network/api_error.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repo;

  bool loading = false;
  String? error;

  AuthProvider(this.repo);

  Future<void> login(String email, String password) async {
    await _run(() => repo.login(email, password));
  }

  Future<void> register(String email, String password) async {
    await _run(() => repo.register(email, password));
  }

  Future<void> logout() async {
    await _run(() => repo.logout());
  }

  Future<void> _run(Future<void> Function() fn) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await fn();
    } catch (e) {
      error = ApiError.from(e).message;   // 👈 AQUÍ
    } finally {
      loading = false;
      notifyListeners();
    }
  }
    void clearError() {
    error = null;
    notifyListeners();
  }

}
