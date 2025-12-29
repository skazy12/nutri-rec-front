import 'package:dio/dio.dart';

class ApiError {
  final String message;
  final int? statusCode;

  ApiError({required this.message, this.statusCode});

  @override
  String toString() => message;

  static ApiError from(dynamic error) {
    // DioException
    if (error is DioException) {
      final status = error.response?.statusCode;

      // Si el backend devuelve un JSON con "message"
      final data = error.response?.data;
      String? backendMsg;

      if (data is Map<String, dynamic>) {
        // intenta campos comunes
        backendMsg = (data['message'] ?? data['error'] ?? data['detail'])?.toString();
      } else if (data is String) {
        backendMsg = data;
      }

      // 1) Mensajes según status code
      if (status == 401) {
        return ApiError(
          message: 'Usuario y/o contraseña incorrectos',
          statusCode: status,
        );
      }

      if (status == 400) {
        return ApiError(message: backendMsg ?? 'Datos inválidos. Revisa lo ingresado.', statusCode: status);
      }
      if (status == 409) {
        return ApiError(message: backendMsg ?? 'Ese correo ya está registrado.', statusCode: status);
      }
      if (status != null && status >= 500) {
        return ApiError(message: 'El servidor tuvo un problema. Intenta más tarde.', statusCode: status);
      }

      // 2) Errores de conexión / timeouts
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiError(message: 'La conexión tardó demasiado. Intenta otra vez.', statusCode: status);
        case DioExceptionType.connectionError:
          return ApiError(message: 'No hay conexión con el servidor. Revisa tu Wi-Fi.', statusCode: status);
        default:
          break;
      }

      // 3) Fallback
      return ApiError(message: backendMsg ?? 'Ocurrió un error. Intenta nuevamente.', statusCode: status);
    }

    // Otros errores
    return ApiError(message: 'Ocurrió un error inesperado.');
  }
}
