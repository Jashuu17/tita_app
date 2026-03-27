// lib/constants/app_constants.dart
class AppConstants {
  static const String baseUrl = 'https://tita-backend.onrender.com';

  // Auth
  static const String registerEndpoint = '/api/auth/register';
  static const String loginEndpoint    = '/api/auth/login';

  // Timetable
  static const String timetableEndpoint = '/api/timetable';

  // Device
  static const String deviceEndpoint  = '/api/device';
  static const String devicesEndpoint = '/api/device'; // alias

  // TTS
  static const String ttsEndpoint = '/api/tts/generate';

  // Chat
  static const String chatEndpoint = '/api/chat';

  // Users (no real endpoint in backend — kept for UI compatibility)
  static const String usersEndpoint = '/api/users';

  // Storage keys
  static const String tokenKey     = 'auth_token';
  static const String roleKey      = 'user_role';
  static const String userIdKey    = 'user_id';
  static const String userEmailKey = 'user_email';

  // Roles — backend expects exactly "Admin" or "User"
  static const String roleAdmin = 'Admin';
  static const String roleUser  = 'User';

  // 60s for Render free tier cold start
  static const Duration requestTimeout = Duration(seconds: 60);
}
