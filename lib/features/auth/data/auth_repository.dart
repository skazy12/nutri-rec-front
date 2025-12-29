import '../../../core/storage/token_storage.dart';
import 'auth_api.dart';

class AuthRepository {
  final AuthApi api;
  final TokenStorage storage;

  AuthRepository({required this.api, required this.storage});

  Future<void> register(String email, String password) async {
    final res = await api.register(email: email, password: password);
    await storage.saveTokens(accessToken: res.accessToken, refreshToken: res.refreshToken);
  }

  Future<void> login(String email, String password) async {
    final res = await api.login(email: email, password: password);
    await storage.saveTokens(accessToken: res.accessToken, refreshToken: res.refreshToken);
  }

  Future<void> logout() async {
    final rt = await storage.getRefreshToken();
    if (rt != null) {
      await api.logout(refreshToken: rt);
    }
    await storage.clear();
  }

  Future<bool> tryRefresh() async {
    final rt = await storage.getRefreshToken();
    if (rt == null) return false;
    final res = await api.refresh(refreshToken: rt);
    await storage.saveTokens(accessToken: res.accessToken, refreshToken: res.refreshToken);
    return true;
  }
}
