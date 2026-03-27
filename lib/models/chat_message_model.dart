// lib/models/chat_message_model.dart
// Backend message shape: { _id, deviceId, sender, text, createdAt }

class ChatMessage {
  final String id;
  final String deviceId;
  final String sender;   // email or name — stored as "sender" in backend
  final String text;     // message body — stored as "text" in backend
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.deviceId,
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id:        json['_id']?.toString() ?? json['id']?.toString() ?? '',
      deviceId:  json['deviceId']?.toString() ?? '',
      sender:    json['sender']?.toString() ?? '',
      text:      json['text']?.toString() ?? '',
      timestamp: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id':       id,
        'deviceId':  deviceId,
        'sender':    sender,
        'text':      text,
        'createdAt': timestamp.toIso8601String(),
      };

  String get displayName => sender.contains('@') ? sender.split('@').first : sender;

  static List<ChatMessage> get placeholders => [
        ChatMessage(
          id: 'msg_001', deviceId: 'dev_001',
          sender: 'admin@tita.com', text: 'Timetable updated for next week.',
          timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        ChatMessage(
          id: 'msg_002', deviceId: 'dev_001',
          sender: 'john@tita.com', text: 'Thanks! Any changes on Friday?',
          timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
        ),
        ChatMessage(
          id: 'msg_003', deviceId: 'dev_001',
          sender: 'admin@tita.com', text: 'Yes, Physics moved to 10:30 AM.',
          timestamp: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        ChatMessage(
          id: 'msg_004', deviceId: 'dev_001',
          sender: 'sarah@tita.com', text: 'What about Math class?',
          timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
        ),
        ChatMessage(
          id: 'msg_005', deviceId: 'dev_001',
          sender: 'admin@tita.com', text: 'Math remains at the usual time.',
          timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
        ),
      ];
}
