// lib/screens/user/user_devices_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';
import '../../models/device_model.dart';
import '../../services/device_service.dart';
import '../../services/device_notifier.dart';
import '../../widgets/app_widgets.dart';
import '../chat_screen.dart';
import 'user_timetable_screen.dart';

class UserDevicesScreen extends StatefulWidget {
  const UserDevicesScreen({super.key});

  @override
  State<UserDevicesScreen> createState() => _UserDevicesScreenState();
}

class _UserDevicesScreenState extends State<UserDevicesScreen> {
  List<DeviceModel> _devices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_onDevices);
    // Always force-load user devices — never use admin cached data
    DeviceNotifier.instance.loadMyDevices();
  }

  @override
  void dispose() {
    DeviceNotifier.instance.removeListener(_onDevices);
    super.dispose();
  }

  void _onDevices() {
    if (mounted) setState(() { _devices = DeviceNotifier.instance.devices; _loading = false; });
  }

  Future<void> _load() async { await DeviceNotifier.instance.loadMyDevices(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(title: const Text('My Devices')),
      body: _loading
          ? const LoadingState()
          : _devices.isEmpty
              ? const EmptyState(
                  icon: Icons.devices_other_outlined,
                  title: 'No Devices',
                  subtitle: 'You haven\'t been assigned any devices yet',
                )
              : RefreshIndicator(
                  color: AppTheme.black,
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(24),
                    itemCount: _devices.length,
                    itemBuilder: (_, i) {
                      final device = _devices[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: device.isOnline
                                          ? AppTheme.black
                                          : AppTheme.lightGray,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(Icons.devices,
                                        size: 22,
                                        color: device.isOnline
                                            ? AppTheme.white
                                            : AppTheme.darkGray),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(device.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge),
                                        if (device.location != null)
                                          Text(device.location!,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(isActive: device.isOnline),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  _ActionButton(
                                    icon: Icons.calendar_today_outlined,
                                    label: 'Schedule',
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            UserTimetableScreen(device: device),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  _ActionButton(
                                    icon: Icons.chat_bubble_outline,
                                    label: 'Chat',
                                    filled: true,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ChatScreen(device: device),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                          .animate(delay: (i * 80).ms)
                          .fadeIn(duration: 300.ms)
                          .slideY(begin: 0.05, end: 0);
                    },
                  ),
                ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.filled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: filled ? AppTheme.black : AppTheme.lightGray,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: filled ? AppTheme.white : AppTheme.darkGray),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: filled ? AppTheme.white : AppTheme.darkGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
