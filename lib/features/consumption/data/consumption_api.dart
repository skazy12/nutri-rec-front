import 'package:dio/dio.dart';

class ConsumptionApi {
  final Dio dio;
  ConsumptionApi(this.dio);

  String _dateOnly(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> markConsumed({
    required String planItemId,
    required DateTime fecha,
  }) async {
    // Registra el consumo del plan item en una fecha (YYYY-MM-DD).
    await dio.post(
      '/api/consumption/log',
      data: {
        'planItemId': planItemId,
        'fecha': _dateOnly(fecha),
        'consumido': true,
      },
    );
  }

  Future<void> undoConsumed({
    required String planItemId,
    required DateTime fecha,
  }) async {
    // Elimina el registro de consumo para permitir desmarcar.
    await dio.delete(
      '/api/consumption/log',
      queryParameters: {
        'planItemId': planItemId,
        'fecha': _dateOnly(fecha),
      },
    );
  }
}
