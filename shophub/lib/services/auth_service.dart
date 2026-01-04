// File: shophub/lib/services/auth_service.dart
/// Updated AuthService - Fixed login timeout and error handling
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class AuthService {
  Future<Map<String, dynamic>> login(String identifier, String password) async {
    // Use timeout to prevent hanging forever
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api/v1/auth/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'username': identifier, 'password': password},
    ).timeout(const Duration(seconds: 15)); // 15 sec timeout

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      final errorBody = response.body.isNotEmpty ? json.decode(response.body) : {};
      final detail = errorBody['detail'] ?? 'Unknown error';
      throw Exception('Login failed (${response.statusCode}): $detail');
    }
  }
}