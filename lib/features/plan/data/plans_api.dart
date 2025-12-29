import 'package:dio/dio.dart';

class PlansApi {
  final Dio dio;
  PlansApi(this.dio);

  Future<Map<String, dynamic>> latest() async {
    final r = await dio.get('/api/plans/latest');
    return Map<String, dynamic>.from(r.data);
  }
}
