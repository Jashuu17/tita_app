// lib/services/auth_service.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'api_service.dart';

class AuthService {
  static Future<AuthResult> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    // Exactly what your backend controller expects:
    // const { email, password, confirmPassword, role } = req.body;
    // role must be "Admin" or "User" (capital A/U)
    final response = await ApiService.post(
      AppConstants.registerEndpoint,
      {
        'email': email.trim(),
        'password': password.trim(),
        'confirmPassword': confirmPassword.trim(),
        'role': role, // "Admin" or "User"
      },
      auth: false,
    );

    debugPrint('[REGISTER] status=${response.statusCode} body=${response.data}');

    if (response.success) {
      return AuthResult(success: true, message: 'Account created successfully');
    }
    final msg = response.data?['message']?.toString() ??
        response.error ??
        'Registration failed';
    return AuthResult(success: false, error: msg);
  }

  static Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post(
      AppConstants.loginEndpoint,
      {
        'email': email.trim(),
        'password': password.trim(),
      },
      auth: false,
    );

    debugPrint('[LOGIN] status=${response.statusCode} body=${response.data}');

    if (response.success && response.data != null) {
      final data = response.data;
      final bool ok = data['success'] == true;
      final String? token = data['token']?.toString();
      final String role = data['role']?.toString() ?? AppConstants.roleUser;

      if (ok && token != null && token.isNotEmpty) {
        await _save(token, role, email.trim());
        return AuthResult(success: true, role: role);
      }
      return AuthResult(
        success: false,
        error: data['message']?.toString() ?? 'Login failed',
      );
    }
    return AuthResult(
      success: false,
      error: response.data?['message']?.toString() ??
          response.error ??
          'Invalid credentials',
    );
  }

  static Future<void> _save(String token, String role, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setString(AppConstants.roleKey, role);
    await prefs.setString(AppConstants.userEmailKey, email);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<SessionData?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    final role = prefs.getString(AppConstants.roleKey);
    final email = prefs.getString(AppConstants.userEmailKey) ?? '';
    if (token != null && token.isNotEmpty && role != null) {
      return SessionData(token: token, role: role, email: email);
    }
    return null;
  }
}

class AuthResult {
  final bool success;
  final String? error;
  final String? message;
  final String? role;
  AuthResult({required this.success, this.error, this.message, this.role});
}

class SessionData {
  final String token;
  final String role;
  final String email;
  SessionData({required this.token, required this.role, required this.email});
  bool get isAdmin => role == AppConstants.roleAdmin; // "Admin"
}
