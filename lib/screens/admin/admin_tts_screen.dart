// lib/screens/admin/admin_tts_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';
import '../../models/device_model.dart';
import '../../services/device_notifier.dart';
import '../../services/tts_service.dart';
import '../../widgets/app_widgets.dart';

class AdminTtsScreen extends StatefulWidget {
  const AdminTtsScreen({super.key});
  @override
  State<AdminTtsScreen> createState() => _AdminTtsScreenState();
}

class _AdminTtsScreenState extends State<AdminTtsScreen> {
  List<DeviceModel> _devices     = [];
  Set<String>       _selectedIds = {};
  final _textCtrl = TextEditingController();
  bool   _loading    = true;
  bool   _sending    = false;
  String _statusMsg  = '';

  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_onDevicesChanged);
    DeviceNotifier.instance.load();
  }

  @override
  void dispose() {
    DeviceNotifier.instance.removeListener(_onDevicesChanged);
    _textCtrl.dispose();
    super.dispose();
  }

  void _onDevicesChanged() {
    if (mounted) {
      setState(() {
        _devices = DeviceNotifier.instance.devices;
        _loading  = false;
      });
    }
  }

  Future<void> _sendTts() async {
    final text = _textCtrl.text.trim();
    if (_selectedIds.isEmpty) {
      showAppSnackbar(context, 'Select at least one device', isError: true);
      return;
    }
    if (text.isEmpty) {
      showAppSnackbar(context, 'Enter a message first', isError: true);
      return;
    }

    setState(() {
      _sending   = true;
      _statusMsg = 'Generating audio...';
    });

    int     success   = 0;
    String? lastError;
    final   ids       = _selectedIds.toList();

    for (int i = 0; i < ids.length; i++) {
      if (mounted) {
        setState(() => _statusMsg = 'Sending to device ${i + 1} of ${ids.length}...');
      }
      final r = await TtsService.sendTts(deviceId: ids[i], text: text);
      if (r.success) success++;
      else lastError = r.error;
    }

    if (!mounted) return;
    setState(() {
      _sending   = false;
      _statusMsg = '';
    });

    if (success > 0) {
      final msg = success == 1 ? 'TTS sent to 1 device' : 'TTS sent to $success devices';
      showAppSnackbar(context, msg, isSuccess: true);
      _textCtrl.clear();
      setState(() => _selectedIds.clear());
    } else {
      showAppSnackbar(context, lastError ?? 'Failed to send TTS', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(title: const Text('Send TTS')),
      body: _loading
          ? const LoadingState()
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header card
                        AppCard(
                          backgroundColor: AppTheme.black,
                          padding: const EdgeInsets.all(20),
                          child: Row(children: [
                            Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(
                                  color: Colors.white12,
                                  borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.record_voice_over,
                                  color: AppTheme.white, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Text to Speech',
                                    style: TextStyle(color: AppTheme.white,
                                        fontSize: 16, fontWeight: FontWeight.w600)),
                                Text('Sends announcement audio to devices',
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 12)),
                              ],
                            )),
                          ]),
                        ).animate().fadeIn(duration: 300.ms),
                        const SizedBox(height: 28),

                        // Message input
                        const Text('Announcement Text',
                            style: TextStyle(fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.darkGray)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _textCtrl,
                          maxLines: 4,
                          enabled: !_sending,
                          style: Theme.of(context).textTheme.bodyLarge,
                          decoration: InputDecoration(
                            hintText: 'Type the announcement text here...',
                            filled: true,
                            fillColor: AppTheme.lightGray,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                    color: AppTheme.black, width: 1.5)),
                          ),
                        ).animate(delay: 80.ms).fadeIn(duration: 300.ms),
                        const SizedBox(height: 28),

                        // Device selection
                        SectionHeader(
                          title: 'Select Devices',
                          subtitle: 'Tap to select which devices will play the audio',
                        ),
                        const SizedBox(height: 12),

                        if (_devices.isEmpty)
                          const EmptyState(
                            icon: Icons.devices_other,
                            title: 'No Devices',
                            subtitle: 'Add a device from the Devices tab first',
                          )
                        else
                          ..._devices.asMap().entries.map((e) {
                            final device   = e.value;
                            final selected = _selectedIds.contains(device.id);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: GestureDetector(
                                onTap: _sending ? null : () {
                                  setState(() {
                                    if (selected) _selectedIds.remove(device.id);
                                    else _selectedIds.add(device.id);
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    color: selected ? AppTheme.black : AppTheme.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected ? AppTheme.black : AppTheme.divider,
                                      width: 1.5,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(14),
                                  child: Row(children: [
                                    Container(
                                      width: 42, height: 42,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? Colors.white24
                                            : AppTheme.lightGray,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(Icons.devices, size: 20,
                                          color: selected
                                              ? AppTheme.white
                                              : AppTheme.darkGray),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(device.name,
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: selected
                                                    ? AppTheme.white
                                                    : AppTheme.black)),
                                        if (device.location != null &&
                                            device.location!.isNotEmpty)
                                          Text(device.location!,
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: selected
                                                      ? Colors.white60
                                                      : AppTheme.darkGray)),
                                      ],
                                    )),
                                    // Checkbox
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 22, height: 22,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppTheme.white
                                            : Colors.transparent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: selected
                                                ? AppTheme.white
                                                : AppTheme.mediumGray,
                                            width: 1.5),
                                      ),
                                      child: selected
                                          ? const Icon(Icons.check,
                                              size: 14, color: AppTheme.black)
                                          : null,
                                    ),
                                  ]),
                                ),
                              ),
                            ).animate(delay: (e.key * 50).ms).fadeIn(duration: 300.ms);
                          }),

                        const SizedBox(height: 100), // space for bottom button
                      ],
                    ),
                  ),
                ),

                // Fixed bottom area — button NEVER changes label based on selection
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    border: Border(top: BorderSide(color: AppTheme.divider)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Progress indicator while sending
                      if (_sending) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGray,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(children: [
                            const SizedBox(
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: AppTheme.black),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(_statusMsg,
                                style: const TextStyle(
                                    fontSize: 13, color: AppTheme.darkGray))),
                            const Text('~20–60s',
                                style: TextStyle(
                                    fontSize: 11, color: AppTheme.mediumGray)),
                          ]),
                        ),
                      ],
                      // FIXED label — always says "Send TTS"
                      PrimaryButton(
                        label: 'Send TTS',
                        onPressed: _sending ? null : _sendTts,
                        isLoading: _sending,
                        icon: Icons.send_outlined,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
