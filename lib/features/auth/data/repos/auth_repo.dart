import 'package:dio/dio.dart';
import '../../../../core/networks/api_constants.dart';
import '../models/auth_response.dart';

class AuthRepo {
  final Dio _dio;
  AuthRepo(this._dio);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String storeName,
  }) async {
    final res = await _dio.post(ApiConstants.signUp, data: {
      'email': email,
      'password': password,
      'store_name': storeName,
    });
    return AuthResponse.fromJson(res.data as Map<String, dynamic>);
  }

  Future<AuthResponse> logIn({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post(ApiConstants.logIn, data: {
      'email': email,
      'password': password,
    });
    return AuthResponse.fromJson(res.data as Map<String, dynamic>);
  }
}
