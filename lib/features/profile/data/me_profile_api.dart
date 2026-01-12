import 'package:dio/dio.dart';

class MeProfileApi {
  final Dio dio;
  MeProfileApi(this.dio);

  Future<Map<String, dynamic>> updateProfile({
    required String nombre,
    required String sexo, // "M" o "F"
    required int edad,
    required double peso,
    required double talla,
    required String nivelActividad, // Bajo|Moderado|Alto
    required int comidasDiarias, // 1..5
    required String tipoDieta,
    required String objetivoNutricional,
    required List<String> restricciones,
    required List<int> excluirIds,
    required bool almuerzoCenaMisma,

  }) async {
    final r = await dio.put(
      '/api/me/profile',
      data: {
        "nombre": nombre,
        "sexo": sexo,
        "edad": edad,
        "peso": peso,
        "talla": talla,
        "nivelActividad": nivelActividad,
        "comidasDiarias": comidasDiarias,
        "tipoDieta": tipoDieta,
        "objetivoNutricional": objetivoNutricional,
        "restricciones": restricciones,
        "excluirIds": excluirIds,
        "almuerzoCenaMisma": almuerzoCenaMisma,
      },
    );

    return Map<String, dynamic>.from(r.data);
  }

  // ✅ NUEVO: trae el perfil completo (con excluirIds ya “resuelto” por backend)
  Future<Map<String, dynamic>> getProfile() async {
    final r = await dio.get('/api/me/profile');
    return Map<String, dynamic>.from(r.data);
  }
}
