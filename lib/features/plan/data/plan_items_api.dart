import 'package:dio/dio.dart';

class PlanItemsApi {
  final Dio dio;
  PlanItemsApi(this.dio);

  Future<List<dynamic>> alternatives(String planItemId, {int limit = 5}) async {
    final r = await dio.get('/api/plan-items/$planItemId/alternatives', queryParameters: {
      'limit': limit,
    });
    return (r.data as List?) ?? const [];
  }
  // swap de receta en un plan item
   Future<void> swap({
    required String planItemId,
    required int newRecipeId,
    required String motivo,
    required String fecha
  }) async {
    await dio.post(
      '/api/plan-items/$planItemId/swap',
      data: {
        'newRecipeId': newRecipeId,
        'motivo': motivo,
        'fecha': fecha,
      },
    );
  }
}
