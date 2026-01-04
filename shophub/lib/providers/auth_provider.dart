// File: shophub/lib/providers/auth_provider.dart
/// ShopHub - Authentication State Management
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  String? _token;
  bool? _isAdmin;
  bool _isLoading = false;

  String? get token => _token;
  bool get isAuthenticated => _token != null;
  bool get isAdmin => _isAdmin ?? false;
  bool get isLoading => _isLoading;

  Future<void> login(String identifier, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService().login(identifier, password);
      _token = response['access_token'];
      _isAdmin = response['is_admin'] ?? false;

      await _storage.write(key: 'jwt_token', value: _token);
      ApiService().setToken(_token!);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> tryAutoLogin() async {
    final storedToken = await _storage.read(key: 'jwt_token');
    if (storedToken != null) {
      _token = storedToken;
      ApiService().setToken(_token!);
      // Optionally validate token with /me endpoint
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    _isAdmin = null;
    await _storage.delete(key: 'jwt_token');
    ApiService().clearToken();
    notifyListeners();
  }
}