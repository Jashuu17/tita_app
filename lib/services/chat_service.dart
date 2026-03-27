// lib/services/chat_service.dart
// Backend routes (routes/chat.js registered as /api/chat in server.js):
//   GET  /api/chat/:deviceId           → { success, messages: [...] }
//   POST /api/chat/:deviceId           → { success, message: {...} }
//   Message shape: { _id, deviceId, sender, text, createdAt }
import '../models/chat_message_model.dart';
import 'api_service.dart';
import '../constants/app_constants.dart';

class ChatService {
  static Future<ChatResult<List<ChatMessage>>> getMessages(String deviceId) async {
    final response = await ApiService.get(
      '${AppConstants.chatEndpoint}/$deviceId',
    );
    if (response.success && response.data != null) {
      try {
        // Backend returns { success: true, messages: [...] }
        final raw = response.data['messages'] ?? response.data;
        if (raw is List) {
          final list = raw.map((e) => ChatMessage.fromJson(e)).toList();
          return ChatResult(success: true, data: list);
        }
      } catch (_) {}
    }
    return ChatResult(success: true, data: []);
  }

  static Future<ChatResult<ChatMessage>> sendMessage({
    required String deviceId,
    required String sender,
    required String text,
  }) async {
    final response = await ApiService.post(
      '${AppConstants.chatEndpoint}/$deviceId',
      {'sender': sender, 'text': text},
    );
    if (response.success && response.data != null) {
      try {
        // Backend returns { success: true, message: {...} }
        final raw = response.data['message'] ?? response.data;
        return ChatResult(success: true, data: ChatMessage.fromJson(raw));
      } catch (_) {
        return ChatResult(success: true, data: ChatMessage(
          id: '', deviceId: deviceId, sender: sender,
          text: text, timestamp: DateTime.now(),
        ));
      }
    }
    return ChatResult(
      success: false,
      error: response.data?['message']?.toString() ??
          response.error ?? 'Failed to send',
    );
  }
}

class ChatResult<T> {
  final bool success;
  final T? data;
  final String? error;
  ChatResult({required this.success, this.data, this.error});
}
