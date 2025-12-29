import 'package:dio/dio.dart';

class RecommendationApi {
  final Dio dio;
  RecommendationApi(this.dio);

  Future<Map<String, dynamic>> generateForMe({
    required int dias,
    required int topN,
  }) async {
    final r = await dio.get(
      '/api/recommendation/for-me',
      queryParameters: {"dias": dias, "topN": topN},
    );
    return Map<String, dynamic>.from(r.data);
  }
}
