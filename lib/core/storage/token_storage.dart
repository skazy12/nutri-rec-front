import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  // nuevo
  static const _kSessionId = 'session_id';

  final FlutterSecureStorage _s = const FlutterSecureStorage();

  Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await _s.write(key: _kAccess, value: accessToken);
    await _s.write(key: _kRefresh, value: refreshToken);
  }

  Future<String?> getAccessToken() => _s.read(key: _kAccess);
  Future<String?> getRefreshToken() => _s.read(key: _kRefresh);

  // nuevo
  Future<void> saveSessionId(String sessionId) => _s.write(key: _kSessionId, value: sessionId);
  Future<String?> getSessionId() => _s.read(key: _kSessionId);

  Future<void> clear() async {
    await _s.delete(key: _kAccess);
    await _s.delete(key: _kRefresh);
    await _s.delete(key: _kSessionId); // 
  }
}
