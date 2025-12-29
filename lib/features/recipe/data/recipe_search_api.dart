import 'package:dio/dio.dart';

class RecipeSearchApi {
  final Dio dio;
  RecipeSearchApi(this.dio);

  Future<List<Map<String, dynamic>>> search({
    required String q,
    int limit = 10,
  }) async {
    final r = await dio.get(
      '/api/recipes/search',
      queryParameters: {'q': q, 'limit': limit},
    );

    final data = r.data;
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }
}
