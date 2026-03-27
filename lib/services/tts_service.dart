// lib/services/tts_service.dart
// Backend: POST /api/tts/generate  { deviceId, text }
// No auth required. Calls Python Coqui TTS — slow (20-60s), needs long timeout.
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../constants/app_constants.dart';

class TtsService {
  static Future<TtsResult> sendTts({
    required String deviceId,
    required String text,
  }) async {
    debugPrint('[TTS] deviceId="$deviceId"  text="$text"');

    // TTS uses its own 120s timeout — Coqui Python model is slow to generate
    final response = await ApiService.postWithTimeout(
      AppConstants.ttsEndpoint,
      {'deviceId': deviceId, 'text': text},
      timeout: const Duration(seconds: 120),
    );

    debugPrint('[TTS] status=${response.statusCode} success=${response.success} data=${response.data} error=${response.error}');

    if (response.success) {
      return TtsResult(
        success:  true,
        message:  response.data?['message']?.toString() ?? 'TTS generated',
        audioUrl: response.data?['audio_url']?.toString(),
      );
    }

    String error;
    if (response.statusCode == 400) {
      error = 'Missing deviceId or text — check device selection.';
    } else if (response.statusCode == 500) {
      error = 'TTS generation failed on server. Check Render logs — Coqui may have crashed.';
    } else if (response.error?.contains('timeout') == true) {
      error = 'TTS timed out. The Coqui model may be overloaded. Try again.';
    } else {
      error = response.data?['error']?.toString()
           ?? response.error
           ?? 'TTS failed (status ${response.statusCode})';
    }
    return TtsResult(success: false, error: error);
  }
}

class TtsResult {
  final bool    success;
  final String? message;
  final String? error;
  final String? audioUrl;
  TtsResult({required this.success, this.message, this.error, this.audioUrl});
}
