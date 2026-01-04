// File: shophub/lib/services/api_client.dart
/// ShopHub - Core API Client (Singleton)
/// Handles base URL, headers, token, common errors

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  String? _token;

  void setToken(String token) => _token = token;
  void clearToken() => _token = null;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse(
      '$apiBaseUrl$path',
    ).replace(queryParameters: queryParams);
    final response = await http.post(
      uri,
      headers: _headers,
      body: body != null ? json.encode(body) : null,
    );
    return _handleResponse(response);
  }

  Future<List<dynamic>> getList(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse(
      '$apiBaseUrl$path',
    ).replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    final data = _handleResponse(response);
    return data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getMap(String path) async {
    final response = await http.get(
      Uri.parse('$apiBaseUrl$path'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return json.decode(response.body);
    } else {
      final error = response.body.isNotEmpty ? json.decode(response.body) : {};
      throw Exception(
        error['detail'] ?? 'Request failed: ${response.statusCode}',
      );
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse('$apiBaseUrl$path').replace(queryParameters: queryParams);
    final response = await http.put(
      uri,
      headers: _headers,
      body: body != null ? json.encode(body) : null,
    );
    return _handleResponse(response);
  }

  Future<void> delete(String path) async {
    final response = await http.delete(
      Uri.parse('$apiBaseUrl$path'),
      headers: _headers,
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      _handleResponse(response); // Will throw
    }
  }
}
