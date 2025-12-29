import 'package:dio/dio.dart';

class RecipeLookupApi {
  final Dio dio;
  RecipeLookupApi(this.dio);

  Future<List<Map<String, dynamic>>> lookupByIds(List<int> ids) async {
    final r = await dio.post('/api/recipes/lookup', data: {"ids": ids});
    final list = (r.data as List?) ?? const [];
    return list.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}
