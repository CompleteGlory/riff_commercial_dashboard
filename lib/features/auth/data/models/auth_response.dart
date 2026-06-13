import 'store_manager.dart';

class AuthResponse {
  final String accessToken;
  final StoreManager storeManager;

  AuthResponse({required this.accessToken, required this.storeManager});

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        accessToken: json['access_token'] as String,
        storeManager: StoreManager.fromJson(
            json['store_manager'] as Map<String, dynamic>),
      );
}
