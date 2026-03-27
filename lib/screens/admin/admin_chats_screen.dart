// lib/screens/admin/admin_chats_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';
import '../../models/device_model.dart';
import '../../services/device_service.dart';
import '../../services/device_notifier.dart';
import '../../widgets/app_widgets.dart';
import '../chat_screen.dart';

class AdminChatsScreen extends StatefulWidget {
  const AdminChatsScreen({super.key});

  @override
  State<AdminChatsScreen> createState() => _AdminChatsScreenState();
}

class _AdminChatsScreenState extends State<AdminChatsScreen> {
  List<DeviceModel> _devices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_rebuild);
    if (!DeviceNotifier.instance.loaded) {
      DeviceNotifier.instance.load();
    } else {
      _rebuild();
    }
  }

  @override
  void dispose() {
    DeviceNotifier.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() { _devices = DeviceNotifier.instance.devices; _loading = false; });
  }

  Future<void> _load() async { await DeviceNotifier.instance.load(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(title: const Text('Chats')),
      body: _loading
          ? const LoadingState()
          : _devices.isEmpty
              ? const EmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: 'No Devices',
                  subtitle: 'Add devices to start chatting',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: _devices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final device = _devices[i];
                    return AppCard(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(device: device),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.black,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.chat_bubble_outline,
                                color: AppTheme.white, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(device.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                Text(
                                  device.location ?? 'Device chat group',
                                  style:
                                      Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(isActive: device.isOnline),
                          const SizedBox(width: 8),
                          const Icon(Icons.chevron_right,
                              color: AppTheme.mediumGray, size: 20),
                        ],
                      ),
                    )
                        .animate(delay: (i * 60).ms)
                        .fadeIn(duration: 300.ms)
                        .slideX(begin: 0.05, end: 0);
                  },
                ),
    );
  }
}
