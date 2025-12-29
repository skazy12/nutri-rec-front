import 'package:dio/dio.dart';
import '../storage/token_storage.dart';
import '../../features/auth/data/auth_api.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorage storage;
  final Dio dio;
  final AuthApi authApi;

  bool _refreshing = false;

  AuthInterceptor({required this.storage, required this.dio, required this.authApi});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final access = await storage.getAccessToken();
    if (access != null && access.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final isAuthEndpoint = (err.requestOptions.path.startsWith('/api/auth/'));
    if (err.response?.statusCode == 401 && !isAuthEndpoint) {
      if (_refreshing) return handler.next(err);
      _refreshing = true;

      try {
        final refresh = await storage.getRefreshToken();
        if (refresh == null) {
          _refreshing = false;
          return handler.next(err);
        }

        final res = await authApi.refresh(refreshToken: refresh);
        await storage.saveTokens(accessToken: res.accessToken, refreshToken: res.refreshToken);

        final clone = await dio.fetch(err.requestOptions..headers['Authorization'] = 'Bearer ${res.accessToken}');
        _refreshing = false;
        return handler.resolve(clone);
      } catch (_) {
        _refreshing = false;
        return handler.next(err);
      }
    }

    handler.next(err);
  }
}
