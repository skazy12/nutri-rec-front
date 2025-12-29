import 'package:dio/dio.dart';

class RecipesApi {
  final Dio dio;
  RecipesApi(this.dio);

  Future<Map<String, dynamic>> getById(int id) async {
    final r = await dio.get('/api/recipes/$id');
    return Map<String, dynamic>.from(r.data);
  }
}
