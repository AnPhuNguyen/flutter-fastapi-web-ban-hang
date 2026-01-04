// File: shophub/lib/services/auth_service.dart
/// ShopHub - Authentication Service
import 'api_client.dart';

class AuthService {
  final _client = ApiClient();

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    return await _client.post(
      '/api/v1/auth/login',
      body: {
        'username': identifier,
        'password': password,
      },
    );
  }
}