// lib/services/timetable_service.dart
// Backend routes:
//   GET /api/timetable/:deviceId  → returns { deviceId, columns, rows, ... }
//   PUT /api/timetable/:deviceId  → body: { columns, rows }
import '../models/timetable_model.dart';
import 'api_service.dart';
import '../constants/app_constants.dart';

class TimetableService {
  // Fetch timetable for a device — returns TimetableDoc (columns + rows)
  static Future<TimetableResult<TimetableDoc>> getTimetable(String deviceId) async {
    final response = await ApiService.get(
      '${AppConstants.timetableEndpoint}/$deviceId',
    );
    if (response.success && response.data != null) {
      try {
        return TimetableResult(
          success: true,
          data: TimetableDoc.fromJson(response.data),
        );
      } catch (_) {}
    }
    // Placeholder so UI works even without a device set up yet
    return TimetableResult(success: true, data: TimetableDoc.placeholder(deviceId));
  }

  // Save/update the full timetable for a device
  static Future<TimetableResult<TimetableDoc>> saveTimetable({
    required String deviceId,
    required List<String> columns,
    required List<Map<String, dynamic>> rows,
  }) async {
    final response = await ApiService.put(
      '${AppConstants.timetableEndpoint}/$deviceId',
      {'columns': columns, 'rows': rows},
    );
    if (response.success && response.data != null) {
      return TimetableResult(
        success: true,
        data: TimetableDoc.fromJson(response.data),
      );
    }
    return TimetableResult(
      success: false,
      error: response.data?['message'] ?? response.error ?? 'Failed to save timetable',
    );
  }
}

class TimetableResult<T> {
  final bool success;
  final T? data;
  final String? error;
  TimetableResult({required this.success, this.data, this.error});
}
