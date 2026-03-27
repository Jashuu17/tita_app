// lib/models/device_model.dart
class AssignedUser {
  final String id;
  final String email;
  final String role;
  AssignedUser({required this.id, required this.email, required this.role});

  factory AssignedUser.fromJson(Map<String, dynamic> j) => AssignedUser(
    id:    j['_id']?.toString() ?? '',
    email: j['email']?.toString() ?? '',
    role:  j['role']?.toString() ?? 'User',
  );
}

class DeviceModel {
  final String id;          // the ESP32 deviceId string
  final String name;
  final String? location;
  final String? type;
  final bool isOnline;
  final List<AssignedUser> assignedUsers;

  DeviceModel({
    required this.id,
    required this.name,
    this.location,
    this.type,
    this.isOnline = false,
    this.assignedUsers = const [],
  });

  @override
  bool operator ==(Object other) => other is DeviceModel && other.id == id;
  @override
  int get hashCode => id.hashCode;

  factory DeviceModel.fromJson(Map<String, dynamic> j) {
    // Backend stores deviceId as 'deviceId', _id is the MongoDB id
    final id = j['deviceId']?.toString()
            ?? j['id']?.toString()
            ?? j['_id']?.toString()
            ?? '';

    List<AssignedUser> assigned = [];
    if (j['assignedUsers'] is List) {
      for (final u in j['assignedUsers'] as List) {
        if (u is Map<String, dynamic>) {
          assigned.add(AssignedUser.fromJson(u));
        }
      }
    }

    return DeviceModel(
      id:            id,
      name:          j['name']?.toString() ?? '',
      location:      j['location']?.toString(),
      type:          j['type']?.toString() ?? 'ESP32',
      isOnline:      j['isOnline'] == true || j['is_online'] == true,
      assignedUsers: assigned,
    );
  }

  Map<String, dynamic> toJson() => {
    'deviceId': id,
    'name':     name,
    'location': location,
    'type':     type,
    'isOnline': isOnline,
  };
}
