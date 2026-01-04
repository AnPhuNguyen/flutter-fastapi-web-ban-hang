// File: shophub/lib/providers/auth_provider.dart
/// ShopHub - Authentication State Management
import 'dart:async';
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
        final response = await AuthService().login(identifier, password);
        _token = response['access_token'];
        _isAdmin = response['is_admin'] ?? false;

        await _storage.write(key: 'jwt_token', value: _token);
        ApiClient().setToken(_token!);
      } on TimeoutException {
        throw Exception('Login timeout - check if backend server is running');
      } catch (e) {
        throw Exception('Login error: $e');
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