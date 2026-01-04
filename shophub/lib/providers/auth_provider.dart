// File: shophub/lib/providers/auth_provider.dart
/// ShopHub - Authentication State Management
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shophub/services/auth_service.dart';
import '../constants.dart';
import '../services/api_client.dart';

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
      final response = await http.post(
        Uri.parse('$apiBaseUrl/api/v1/auth/login'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'username': identifier, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _token = data['access_token'];
        _isAdmin = data['is_admin'] ?? false;

        await _storage.write(key: 'jwt_token', value: _token);
        ApiClient().setToken(_token!); // For other services
      } else {
        final error = json.decode(response.body);
        throw Exception(error['detail'] ?? 'Login failed');
      }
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
      ApiClient().setToken(_token!);
      // Optionally validate token with /me endpoint
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    _isAdmin = null;
    await _storage.delete(key: 'jwt_token');
    ApiClient().clearToken();
    notifyListeners();
  }
}