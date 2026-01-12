import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error.dart';
import '../../../core/storage/token_storage.dart';
import '../domain/profile_result.dart';

class ProfileWizardProvider extends ChangeNotifier {
  final ApiClient api;
  final TokenStorage storage;

  ProfileWizardProvider({required this.api, required this.storage});

  // Form fields
  String nombre = '';
  DateTime? fechaNacimiento;
  String sexoUi = 'Masculino'; // UI
  double? pesoKg;
  double? tallaCm;
  String nivelActividad = 'Moderado';

  String tipoDieta = 'Equilibrada';
  String objetivoNutricional = 'Ganar_Músculo';
  int comidasDiarias = 4;

  // restricciones (multi)
  final List<String> restricciones = [];
  String excluirIdsText = ''; // "1,2,3"
  List<int> excluirIds = [];

  // params recomendación
  int diasPlan = 30;
  bool almuerzoCenaMisma = false;

  // ✅ topN constante (NO visible para el usuario)
  static const int topNConst = 150;

  bool loading = false;
  String? error;
  ProfileResult? result;

  String get sexoApi => (sexoUi == 'Femenino') ? 'F' : 'M';

  int _calcEdad(DateTime birth) {
    final now = DateTime.now();
    int age = now.year - birth.year;
    if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) {
      age--;
    }
    return age < 0 ? 0 : age;
  }

  List<int> _parseExcluirIds(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return [];
    return cleaned
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map((e) => int.tryParse(e))
        .whereType<int>()
        .toList();
  }

  void toggleRestriccion(String value) {
    if (value == 'Ninguna') {
      // ✅ Toggle real: si ya está marcada, se desmarca
      if (restricciones.contains('Ninguna')) {
        restricciones.remove('Ninguna');
      } else {
        // ✅ si se marca Ninguna, se limpian las demás
        restricciones
          ..clear()
          ..add('Ninguna');
      }
      notifyListeners();
      return;
    }

    // ✅ si marca cualquier otra, Ninguna se quita
    restricciones.remove('Ninguna');

    if (restricciones.contains(value)) {
      restricciones.remove(value);
    } else {
      restricciones.add(value);
    }

    notifyListeners();
  }


  Future<bool> submitAll() async {
    error = null;
    result = null;
    notifyListeners();

    // Validaciones mínimas
    if (nombre.trim().isEmpty) {
      error = 'Ingresa tu nombre.';
      notifyListeners();
      return false;
    }
    if (fechaNacimiento == null) {
      error = 'Selecciona tu fecha de nacimiento.';
      notifyListeners();
      return false;
    }
    if (pesoKg == null || pesoKg! <= 0) {
      error = 'Ingresa tu peso en kg.';
      notifyListeners();
      return false;
    }
    if (tallaCm == null || tallaCm! <= 0) {
      error = 'Ingresa tu estatura en cm.';
      notifyListeners();
      return false;
    }
    if (comidasDiarias < 1 || comidasDiarias > 5) {
      error = 'Comidas diarias debe estar entre 1 y 5.';
      notifyListeners();
      return false;
    }

    loading = true;
    notifyListeners();

    try {
      final edad = _calcEdad(fechaNacimiento!);

      final profileJson = await api.meProfileApi.updateProfile(
        nombre: nombre.trim(),
        sexo: sexoApi,
        edad: edad,
        peso: pesoKg!,
        talla: tallaCm!,
        nivelActividad: nivelActividad,
        comidasDiarias: comidasDiarias,
        tipoDieta: tipoDieta,
        objetivoNutricional: objetivoNutricional,
        restricciones: restricciones.isEmpty ? ['Ninguna'] : restricciones,
        excluirIds: excluirIds,
        almuerzoCenaMisma: almuerzoCenaMisma,

      );

      // Requerimientos (aproximados)
      result = ProfileResult.fromJson(profileJson);

      // 1) Genera recomendación (no mostramos esto, solo para persistir sesión/plan en backend)
      await api.recommendationApi.generateForMe(dias: diasPlan, topN: topNConst);

      // 2) Trae plan latest (esto sí se mostrará en home)
      final latest = await api.plansApi.latest();
      final sessionId = (latest['sessionId'] ?? '').toString();
      if (sessionId.isNotEmpty) {
        await storage.saveSessionId(sessionId);
      }

      loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      loading = false;
      error = ApiError.from(e).message;
      notifyListeners();
      return false;
    }
  }
}
