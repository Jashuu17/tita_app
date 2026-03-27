// lib/screens/admin/admin_dashboard.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/app_theme.dart';
import '../../constants/app_constants.dart';
import '../../services/auth_service.dart';
import '../../services/device_service.dart';
import '../../services/device_notifier.dart';
import '../../services/user_service.dart';
import '../../models/device_model.dart';

import '../../widgets/app_widgets.dart';
import 'admin_devices_screen.dart';
import 'admin_users_screen.dart';
import 'admin_timetable_screen.dart';
import 'admin_tts_screen.dart';
import 'admin_chats_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  String _userEmail = '';

  final List<Widget> _screens = const [
    _AdminHomeTab(),
    AdminDevicesScreen(),
    AdminUsersScreen(),
    AdminTimetableScreen(),
    AdminChatsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userEmail = prefs.getString(AppConstants.userEmailKey) ?? '';
    });
  }

  Future<void> _logout() async {
    final confirm = await showConfirmDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (confirm == true && mounted) {
      await AuthService.logout();
      DeviceNotifier.instance.reset();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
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
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Schedule',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              activeIcon: Icon(Icons.chat_bubble),
              label: 'Chats',
            ),
          ],
        ),
      ),
    );
  }
}

// Home Tab
class _AdminHomeTab extends StatefulWidget {
  const _AdminHomeTab();

  @override
  State<_AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends State<_AdminHomeTab> {
  List<DeviceModel> _devices = [];
  List<UserModel> _users = [];
  bool _loading = true;
  String _email = '';

  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_onDevices);
    _loadEmail();
    _loadUsers();
    if (!DeviceNotifier.instance.loaded) {
      DeviceNotifier.instance.load();
    } else {
      _onDevices();
    }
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

  Future<void> _loadUsers() async {
    final userResult = await UserService.getUsers();
    if (mounted) setState(() { _users = userResult.data ?? []; });
  }

  Future<void> _load() async {
    await DeviceNotifier.instance.load();
    await _loadUsers();
  }

  @override
  Widget build(BuildContext context) {
    final online = _devices.where((d) => d.isOnline).length;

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
                if (context.mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
              child: AppAvatar(
                name: _email.isNotEmpty ? _email.split('@').first : 'A',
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
                    Text(
                      'Good morning,',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      _email.split('@').first.capitalize(),
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 28),
                    // Stats row
                    Row(
                      children: [
                        _StatCard(
                          label: 'Devices',
                          value: _devices.length.toString(),
                          icon: Icons.devices,
                          sub: '$online online',
                        ),
                        const SizedBox(width: 12),
                        _StatCard(
                          label: 'Users',
                          value: _users.length.toString(),
                          icon: Icons.people,
                          sub: 'registered',
                        ),
                      ],
                    ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
                    const SizedBox(height: 32),
                    // Quick actions
                    SectionHeader(
                      title: 'Quick Actions',
                      subtitle: 'Manage your TITA setup',
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.2,
                      children: [
                        _QuickActionCard(
                          icon: Icons.record_voice_over_outlined,
                          label: 'Send TTS',
                          subtitle: 'Text to speech',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdminTtsScreen()),
                          ),
                        ),
                        _QuickActionCard(
                          icon: Icons.calendar_month_outlined,
                          label: 'Timetable',
                          subtitle: 'Manage schedules',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const AdminTimetableScreen()),
                          ),
                        ),
                        _QuickActionCard(
                          icon: Icons.person_add_outlined,
                          label: 'Add User',
                          subtitle: 'Manage access',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdminUsersScreen()),
                          ),
                        ),
                        _QuickActionCard(
                          icon: Icons.devices_other_outlined,
                          label: 'Devices',
                          subtitle: 'View & manage',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AdminDevicesScreen()),
                          ),
                        ),
                      ],
                    ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
                    const SizedBox(height: 32),
                    SectionHeader(title: 'Devices'),
                    const SizedBox(height: 16),
                    ..._devices.take(3).map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _DeviceRow(device: d),
                          ).animate(delay: 300.ms).fadeIn(duration: 400.ms),
                        ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final String sub;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: AppTheme.darkGray),
            const SizedBox(height: 12),
            Text(value,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: 28,
                    )),
            const SizedBox(height: 2),
            Text(label,
                style: Theme.of(context).textTheme.titleMedium),
            Text(sub,
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppTheme.black),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: Theme.of(context).textTheme.titleLarge),
              Text(subtitle,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  final DeviceModel device;

  const _DeviceRow({required this.device});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.devices, size: 20, color: AppTheme.darkGray),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device.name,
                    style: Theme.of(context).textTheme.titleMedium),
                if (device.location != null)
                  Text(device.location!,
                      style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          StatusBadge(isActive: device.isOnline),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
