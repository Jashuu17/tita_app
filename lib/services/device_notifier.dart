// lib/services/device_notifier.dart
import 'package:flutter/foundation.dart';
import '../models/device_model.dart';
import 'device_service.dart';

class DeviceNotifier extends ChangeNotifier {
  static final DeviceNotifier instance = DeviceNotifier._();
  DeviceNotifier._();

  List<DeviceModel> _devices = [];
  bool _loaded = false;
  // Track which mode was last loaded so screens can detect stale data
  bool _loadedAsAdmin = false;

  List<DeviceModel> get devices      => _devices;
  bool              get loaded       => _loaded;
  bool              get loadedAsAdmin => _loadedAsAdmin;

  // Call this on logout to clear cached devices
  void reset() {
    _devices = [];
    _loaded  = false;
    _loadedAsAdmin = false;
    notifyListeners();
  }

  // Admin: load ALL devices
  Future<void> load() async {
    _devices = await DeviceService.getDevices();
    _loaded        = true;
    _loadedAsAdmin = true;
    notifyListeners();
  }

  // User: load ONLY devices assigned to the logged-in user
  // Always force-fetches — never uses admin cached data
  Future<void> loadMyDevices() async {
    _devices = await DeviceService.getMyDevices();
    _loaded        = true;
    _loadedAsAdmin = false;
    notifyListeners();
  }

  Future<bool> add({
    required String name,
    required String deviceId,
    String? location,
    String? type,
  }) async {
    final device = await DeviceService.addDevice(
      name: name, deviceId: deviceId, location: location, type: type,
    );
    if (device != null) { await load(); return true; }
    return false;
  }

  Future<void> remove(String deviceId) async {
    await DeviceService.removeDevice(deviceId);
    _devices = _devices.where((d) => d.id != deviceId).toList();
    notifyListeners();
  }

  Future<DeviceModel?> assignUser({
    required String deviceId,
    required String userId,
    required bool assign,
  }) async {
    final updated = await DeviceService.assignUser(
      deviceId: deviceId, userId: userId, assign: assign,
    );
    if (updated != null) {
      _devices = _devices.map((d) => d.id == deviceId ? updated : d).toList();
      notifyListeners();
    }
    return updated;
  }
}
