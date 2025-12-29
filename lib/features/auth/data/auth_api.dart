import 'package:dio/dio.dart';
import 'auth_models.dart';

class AuthApi {
  final Dio dio;
  AuthApi(this.dio);

  Future<AuthResponse> register({required String email, required String password}) async {
    final r = await dio.post('/api/auth/register', data: {'email': email, 'password': password});
    return AuthResponse.fromJson(Map<String, dynamic>.from(r.data));
  }

  Future<AuthResponse> login({required String email, required String password}) async {
    final r = await dio.post('/api/auth/login', data: {'email': email, 'password': password});
    return AuthResponse.fromJson(Map<String, dynamic>.from(r.data));
  }

  Future<AuthResponse> refresh({required String refreshToken}) async {
    final r = await dio.post('/api/auth/refresh', data: {'refreshToken': refreshToken});
    return AuthResponse.fromJson(Map<String, dynamic>.from(r.data));
  }

  Future<void> logout({required String refreshToken}) async {
    await dio.post('/api/auth/logout', data: {'refreshToken': refreshToken});
  }
}
