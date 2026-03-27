// lib/services/device_service.dart
// Devices are stored in MongoDB via backend — fully persistent across sessions.
// Endpoints:
//   GET    /api/devices       → { success, devices: [...] }  all devices (admin)
//   GET    /api/devices/my    → { success, devices: [...] }  assigned devices (user)
//   POST   /api/devices       → { success, device }          create device
//   DELETE /api/devices/:id   → { success }                  delete device
//   PUT    /api/devices/:id/assign → { userId, assign:bool } assign/unassign user
import 'package:flutter/foundation.dart';
import '../models/device_model.dart';
import 'api_service.dart';

class DeviceService {
  // Admin — get ALL devices
  static Future<List<DeviceModel>> getDevices() async {
    try {
      final r = await ApiService.get('/api/devices');
      if (r.success && r.data != null) {
        final list = r.data['devices'] as List? ?? [];
        return list.map((e) => DeviceModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('[DeviceService] getDevices error: $e');
    }
    return [];
  }

  // User — get only devices assigned to logged-in user
  static Future<List<DeviceModel>> getMyDevices() async {
    try {
      final r = await ApiService.get('/api/devices/my');
      if (r.success && r.data != null) {
        final list = r.data['devices'] as List? ?? [];
        return list.map((e) => DeviceModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('[DeviceService] getMyDevices error: $e');
    }
    return [];
  }

  // Create device — saves to MongoDB
  static Future<DeviceModel?> addDevice({
    required String name,
    required String deviceId,
    String? location,
    String? type,
  }) async {
    try {
      final r = await ApiService.post('/api/devices', {
        'deviceId': deviceId,
        'name':     name,
        'location': location ?? '',
        'type':     type ?? 'ESP32',
      });
      if (r.success && r.data != null) {
        return DeviceModel.fromJson(r.data['device']);
      }
      debugPrint('[DeviceService] addDevice failed: ${r.error}');
    } catch (e) {
      debugPrint('[DeviceService] addDevice error: $e');
    }
    return null;
  }

  // Delete device from MongoDB
  static Future<bool> removeDevice(String deviceId) async {
    try {
      final r = await ApiService.delete('/api/devices/$deviceId');
      return r.success;
    } catch (e) {
      debugPrint('[DeviceService] removeDevice error: $e');
      return false;
    }
  }

  // Assign or unassign a user from a device
  static Future<DeviceModel?> assignUser({
    required String deviceId,
    required String userId,
    required bool assign,
  }) async {
    try {
      final r = await ApiService.put(
        '/api/devices/$deviceId/assign',
        {'userId': userId, 'assign': assign},
      );
      if (r.success && r.data != null) {
        return DeviceModel.fromJson(r.data['device']);
      }
    } catch (e) {
      debugPrint('[DeviceService] assignUser error: $e');
    }
    return null;
  }
}
