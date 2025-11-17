import 'package:dio/dio.dart';

class ApiService {
  final Dio dio;
  ApiService({Dio? dio}) : dio = dio ?? Dio();

  Future<Response> get(String path, {Map<String, dynamic>? query}) async {
    return dio.get(path, queryParameters: query);
  }

  Future<Response> post(String path, dynamic data) async {
    return dio.post(path, data: data);
  }
}
