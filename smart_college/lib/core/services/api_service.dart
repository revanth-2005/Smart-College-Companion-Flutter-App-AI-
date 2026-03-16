import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_college/core/app_router.dart';

class ApiService {
  static const String authTokenKey = 'auth_token';

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(authTokenKey);
  }

  Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(authTokenKey, token);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(authTokenKey);
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  void _handleError(http.Response response) {
    if (response.statusCode == 401) {
      clearToken();
      // Navigate to login
      try {
        // Using root navigator to kick user out
        AppRouter.router.go('/login');
      } catch (e) {
        // Fallback
      }
    }
  }

  Future<http.Response> get(String url) async {
    final headers = await _getHeaders();
    final res = await http.get(Uri.parse(url), headers: headers);
    _handleError(res);
    return res;
  }

  Future<http.Response> post(String url, {Map<String, dynamic>? body}) async {
    final headers = await _getHeaders();
    final res = await http.post(
      Uri.parse(url),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
    _handleError(res);
    return res;
  }

  Future<http.Response> put(String url, {Map<String, dynamic>? body}) async {
    final headers = await _getHeaders();
    final res = await http.put(
      Uri.parse(url),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
    _handleError(res);
    return res;
  }

  Future<http.Response> delete(String url) async {
    final headers = await _getHeaders();
    final res = await http.delete(Uri.parse(url), headers: headers);
    _handleError(res);
    return res;
  }
}
