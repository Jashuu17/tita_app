// lib/screens/user/user_dashboard.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../services/auth_service.dart';
import '../../services/device_service.dart';
import '../../services/device_notifier.dart';
import '../../models/device_model.dart';
import '../../widgets/app_widgets.dart';
import 'user_devices_screen.dart';
import '../chat_screen.dart';
import 'user_timetable_screen.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    _UserHomeTab(),
    UserDevicesScreen(),
    UserTimetableScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider)),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (i) => setState(() => _selectedIndex = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view_outlined),
              activeIcon: Icon(Icons.grid_view_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.devices_outlined),
              activeIcon: Icon(Icons.devices),
              label: 'Devices',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
          ],
        ),
      ),
    );
  }
}

class _UserHomeTab extends StatefulWidget {
  const _UserHomeTab();

  @override
  State<_UserHomeTab> createState() => _UserHomeTabState();
}

class _UserHomeTabState extends State<_UserHomeTab> {
  List<DeviceModel> _devices = [];
  bool _loading = true;
  String _email = '';

  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_onDevices);
    _loadEmail();
    // Always force-load — never use admin cached device list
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

  Future<void> _loadEmail() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _email = prefs.getString(AppConstants.userEmailKey) ?? '');
  }

  Future<void> _load() async {
    await DeviceNotifier.instance.loadMyDevices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('TITA'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () async {
                await AuthService.logout();
                DeviceNotifier.instance.reset();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              child: AppAvatar(
                name: _email.isNotEmpty ? _email.split('@').first : 'U',
                size: 34,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const LoadingState()
          : RefreshIndicator(
              color: AppTheme.black,
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello,',
                        style: Theme.of(context).textTheme.bodyMedium),
                    Text(
                      _email.split('@').first.capitalize(),
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 28),
                    // Today's schedule card
                    _TodayCard().animate().fadeIn(duration: 300.ms),
                    const SizedBox(height: 28),
                    SectionHeader(
                      title: 'My Devices',
                      subtitle: 'Devices you have access to',
                    ),
                    const SizedBox(height: 16),
                    _devices.isEmpty
                        ? const EmptyState(
                            icon: Icons.devices_other_outlined,
                            title: 'No Devices Assigned',
                            subtitle:
                                'Contact your admin to get device access',
                          )
                        : Column(
                            children: _devices
                                .asMap()
                                .entries
                                .map((e) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: AppCard(
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ChatScreen(
                                                device: e.value),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 44,
                                              height: 44,
                                              decoration: BoxDecoration(
                                                color: e.value.isOnline
                                                    ? AppTheme.black
                                                    : AppTheme.lightGray,
                                                borderRadius:
                                                    BorderRadius.circular(11),
                                              ),
                                              child: Icon(Icons.devices,
                                                  size: 20,
                                                  color: e.value.isOnline
                                                      ? AppTheme.white
                                                      : AppTheme.darkGray),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(e.value.name,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium),
                                                  Text(
                                                      e.value.location ??
                                                          e.value.type ??
                                                          '',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall),
                                                ],
                                              ),
                                            ),
                                            StatusBadge(
                                                isActive: e.value.isOnline),
                                            const SizedBox(width: 8),
                                            const Icon(Icons.chat_bubble_outline,
                                                size: 16,
                                                color: AppTheme.mediumGray),
                                          ],
                                        ),
                                      ),
                                    ).animate(delay: (e.key * 60).ms).fadeIn())
                                .toList(),
                          ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    final today = days[now.weekday - 1];

    return AppCard(
      backgroundColor: AppTheme.black,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 16, color: Colors.white60),
              const SizedBox(width: 6),
              Text(
                today,
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Check your schedule',
            style: TextStyle(
              color: AppTheme.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'View today\'s timetable for all your devices',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UserTimetableScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'View Schedule',
                style: TextStyle(
                  color: AppTheme.black,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension StringExt on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
