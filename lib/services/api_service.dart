// lib/services/api_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class ApiService {
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  static Future<Map<String, String>> _buildHeaders({bool auth = true}) async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await _getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  static Future<ApiResponse> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    return postWithTimeout(endpoint, body,
        auth: auth, timeout: AppConstants.requestTimeout);
  }

  static Future<ApiResponse> postWithTimeout(
    String endpoint,
    Map<String, dynamic> body, {
    bool auth = true,
    Duration timeout = AppConstants.requestTimeout,
  }) async {
    try {
      final url     = '${AppConstants.baseUrl}' + endpoint;
      final headers = await _buildHeaders(auth: auth);
      final encoded = jsonEncode(body);
      debugPrint('[API POST] $url  timeout=${timeout.inSeconds}s');
      debugPrint('[API BODY] $encoded');
      final res = await http
          .post(Uri.parse(url), headers: headers, body: encoded)
          .timeout(timeout);
      return _handle(res);
    } catch (e) {
      return ApiResponse(success: false, error: _parseError(e));
    }
  }

  static Future<ApiResponse> get(String endpoint) async {
    try {
      final url     = '${AppConstants.baseUrl}' + endpoint;
      final headers = await _buildHeaders();
      debugPrint('[API GET] $url');
      final res = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(AppConstants.requestTimeout);
      return _handle(res);
    } catch (e) {
      return ApiResponse(success: false, error: _parseError(e));
    }
  }

  static Future<ApiResponse> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final url     = '${AppConstants.baseUrl}' + endpoint;
      final headers = await _buildHeaders();
      debugPrint('[API PUT] $url');
      final res = await http
          .put(Uri.parse(url), headers: headers, body: jsonEncode(body))
          .timeout(AppConstants.requestTimeout);
      return _handle(res);
    } catch (e) {
      return ApiResponse(success: false, error: _parseError(e));
    }
  }

  static Future<ApiResponse> delete(String endpoint) async {
    try {
      final url     = '${AppConstants.baseUrl}' + endpoint;
      final headers = await _buildHeaders();
      debugPrint('[API DELETE] $url');
      final res = await http
          .delete(Uri.parse(url), headers: headers)
          .timeout(AppConstants.requestTimeout);
      return _handle(res);
    } catch (e) {
      return ApiResponse(success: false, error: _parseError(e));
    }
  }

  static ApiResponse _handle(http.Response res) {
    debugPrint('[API RESP] ${res.statusCode} <- ${res.request?.url}');
    debugPrint('[API RESP BODY] ${res.body}');
    try {
      final data = jsonDecode(res.body);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return ApiResponse(success: true, data: data, statusCode: res.statusCode);
      }
      final msg = data['message']?.toString()
               ?? data['error']?.toString()
               ?? 'Error ${res.statusCode}';
      return ApiResponse(
          success: false, data: data, error: msg, statusCode: res.statusCode);
    } catch (_) {
      final ok = res.statusCode >= 200 && res.statusCode < 300;
      return ApiResponse(
        success:    ok,
        statusCode: res.statusCode,
        error:      ok ? null : 'Error ${res.statusCode}',
      );
    }
  }

  static String _parseError(dynamic e) {
    final s = e.toString().toLowerCase();
    if (s.contains('timeout'))
      return 'Server is waking up, please try again';
    if (s.contains('socket') || s.contains('connection'))
      return 'No internet connection.';
    return 'Something went wrong. Please try again.';
  }
}

class ApiResponse {
  final bool    success;
  final dynamic data;
  final String? error;
  final int?    statusCode;
  ApiResponse({required this.success, this.data, this.error, this.statusCode});
}
