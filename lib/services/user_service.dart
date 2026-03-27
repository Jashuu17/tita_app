// lib/services/user_service.dart
// Fetches real users from GET /api/users (admin only, requires token)
import '../services/api_service.dart';

class UserModel {
  final String id;
  final String email;
  final String role;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id:        j['_id']?.toString() ?? j['id']?.toString() ?? '',
        email:     j['email']?.toString() ?? '',
        role:      j['role']?.toString() ?? 'User',
        createdAt: j['createdAt']?.toString(),
      );

  String get displayName =>
      email.contains('@') ? email.split('@').first : email;
  bool get isAdmin => role == 'Admin';
}

class UserResult<T> {
  final bool success;
  final T? data;
  final String? error;
  UserResult({required this.success, this.data, this.error});
}

class UserService {
  // GET /api/users — returns { success, users: [...] }
  static Future<UserResult<List<UserModel>>> getUsers() async {
    final response = await ApiService.get('/api/users');
    if (response.success && response.data != null) {
      try {
        final list = response.data['users'] as List;
        return UserResult(
          success: true,
          data: list.map((e) => UserModel.fromJson(e)).toList(),
        );
      } catch (_) {}
    }
    return UserResult(
      success: false,
      error: response.data?['message']?.toString() ??
          response.error ??
          'Failed to load users',
    );
  }

  // DELETE /api/users/:id
  static Future<UserResult<void>> deleteUser(String userId) async {
    final response = await ApiService.delete('/api/users/$userId');
    if (response.success) return UserResult(success: true);
    return UserResult(
      success: false,
      error: response.data?['message']?.toString() ?? 'Failed to delete',
    );
  }
}
