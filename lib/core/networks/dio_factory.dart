import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_constants.dart';

class DioFactory {
  DioFactory._();

  static Dio? _dio;

  static Future<Dio> getDio() async {
    if (_dio != null) return _dio!;
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      validateStatus: (s) => s != null && s < 500,
    ));
    _dio!.interceptors.add(PrettyDioLogger(requestBody: true));
    await _refreshToken();
    return _dio!;
  }

  static Future<void> _refreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('commercial_token') ?? '';
    _dio?.options.headers['Authorization'] = 'Bearer $token';
  }

  static void setToken(String token) {
    _dio?.options.headers['Authorization'] = 'Bearer $token';
  }
}
