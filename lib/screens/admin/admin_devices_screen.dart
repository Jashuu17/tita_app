// lib/screens/admin/admin_devices_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';
import '../../models/device_model.dart';
import '../../services/device_notifier.dart';
import '../../services/user_service.dart';
import '../../widgets/app_widgets.dart';

class AdminDevicesScreen extends StatefulWidget {
  const AdminDevicesScreen({super.key});
  @override
  State<AdminDevicesScreen> createState() => _AdminDevicesScreenState();
}

class _AdminDevicesScreenState extends State<AdminDevicesScreen> {
  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_rebuild);
    DeviceNotifier.instance.load();
  }

  @override
  void dispose() {
    DeviceNotifier.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() { if (mounted) setState(() {}); }

  Future<void> _deleteDevice(DeviceModel d) async {
    final ok = await showConfirmDialog(context,
        title: 'Delete Device',
        message: 'Remove "${d.name}"? This cannot be undone.',
        confirmLabel: 'Delete', destructive: true);
    if (ok != true) return;
    await DeviceNotifier.instance.remove(d.id);
    if (mounted) showAppSnackbar(context, 'Device deleted', isSuccess: true);
  }

  void _showAddDevice() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _AddDeviceSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final devices = DeviceNotifier.instance.devices;
    final loaded  = DeviceNotifier.instance.loaded;

    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('Devices'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _showAddDevice,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: AppTheme.black,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.add, color: AppTheme.white, size: 20),
              ),
            ),
          ),
        ],
      ),
      body: !loaded
          ? const LoadingState()
          : devices.isEmpty
              ? EmptyState(
                  icon: Icons.devices_other,
                  title: 'No Devices Yet',
                  subtitle: 'Tap + to add a device',
                  action: PrimaryButton(
                      label: 'Add Device', onPressed: _showAddDevice, width: 140),
                )
              : RefreshIndicator(
                  color: AppTheme.black,
                  onRefresh: DeviceNotifier.instance.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: devices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _DeviceCard(
                      device:   devices[i],
                      onDelete: () => _deleteDevice(devices[i]),
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => _DeviceDetailScreen(device: devices[i]))),
                    ).animate(delay: (i * 60).ms).fadeIn(duration: 300.ms),
                  ),
                ),
    );
  }
}

// ── Device Card ────────────────────────────────────────────────────────────
class _DeviceCard extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback onDelete;
  final VoidCallback onTap;
  const _DeviceCard({required this.device, required this.onDelete, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: AppTheme.lightGray, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.devices, size: 22, color: AppTheme.darkGray),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(device.name, style: Theme.of(context).textTheme.titleMedium),
            Text(device.id,
                style: const TextStyle(fontSize: 11, color: AppTheme.mediumGray,
                    fontFamily: 'monospace')),
            if (device.location != null && device.location!.isNotEmpty)
              Text(device.location!, style: Theme.of(context).textTheme.bodySmall),
          ])),
          // Assigned user count badge
          if (device.assignedUsers.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: AppTheme.lightGray, borderRadius: BorderRadius.circular(8)),
              child: Text('${device.assignedUsers.length} users',
                  style: const TextStyle(fontSize: 11, color: AppTheme.darkGray,
                      fontWeight: FontWeight.w600)),
            ),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.delete_outline, size: 18, color: AppTheme.mediumGray),
          ),
        ]),
      ),
    );
  }
}

// ── Add Device Sheet ───────────────────────────────────────────────────────
class _AddDeviceSheet extends StatefulWidget {
  const _AddDeviceSheet();
  @override
  State<_AddDeviceSheet> createState() => _AddDeviceSheetState();
}

class _AddDeviceSheetState extends State<_AddDeviceSheet> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _deviceIdCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _type    = 'ESP32';
  bool   _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose(); _deviceIdCtrl.dispose(); _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    final ok = await DeviceNotifier.instance.add(
      name:     _nameCtrl.text.trim(),
      deviceId: _deviceIdCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      type:     _type,
    );

    if (mounted) {
      setState(() => _loading = false);
      if (ok) {
        Navigator.pop(context);
        showAppSnackbar(context, 'Device added', isSuccess: true);
      } else {
        setState(() => _error = 'Device ID already exists or server error.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(
                width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(color: AppTheme.mediumGray,
                    borderRadius: BorderRadius.circular(2)),
              )),
              Text('Add Device', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              const Text('Device ID must match your ESP32 firmware exactly.',
                  style: TextStyle(fontSize: 12, color: AppTheme.darkGray)),
              const SizedBox(height: 20),
              if (_error != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text(_error!,
                      style: const TextStyle(color: AppTheme.error, fontSize: 13)),
                ),
              AppTextField(
                label: 'Device Name *', hint: 'e.g., Classroom A Display',
                controller: _nameCtrl,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Device ID *', hint: 'e.g., ESP32_ROOM101',
                controller: _deviceIdCtrl,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (v.contains(' ')) return 'No spaces allowed';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Location (optional)', hint: 'e.g., Block A, Room 101',
                controller: _locationCtrl,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                decoration: InputDecoration(
                  labelText: 'Device Type', filled: true,
                  fillColor: AppTheme.lightGray,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                items: ['ESP32', 'ESP8266', 'Other']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) { if (v != null) setState(() => _type = v); },
              ),
              const SizedBox(height: 28),
              PrimaryButton(label: 'Add Device', onPressed: _submit, isLoading: _loading),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Device Detail — Assigned Users ────────────────────────────────────────
class _DeviceDetailScreen extends StatefulWidget {
  final DeviceModel device;
  const _DeviceDetailScreen({required this.device});
  @override
  State<_DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<_DeviceDetailScreen> {
  // Tab: 0 = Assigned Users, 1 = Add Users
  int _tab = 0;

  late DeviceModel _device;
  List<UserModel> _allUsers = [];
  bool _loadingUsers = true;
  bool _saving       = false;

  @override
  void initState() {
    super.initState();
    _device = widget.device;
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final r = await UserService.getUsers();
    if (mounted) setState(() { _allUsers = r.data ?? []; _loadingUsers = false; });
  }

  // Users already assigned to this device
  List<AssignedUser> get _assignedUsers => _device.assignedUsers;

  // Users NOT yet assigned (available to add)
  List<UserModel> get _availableUsers => _allUsers
      .where((u) => !_assignedUsers.any((a) => a.id == u.id))
      .toList();

  Future<void> _assign(UserModel user) async {
    setState(() => _saving = true);
    final updated = await DeviceNotifier.instance.assignUser(
      deviceId: _device.id, userId: user.id, assign: true,
    );
    if (mounted) {
      setState(() {
        _saving = false;
        if (updated != null) _device = updated;
      });
      showAppSnackbar(context, '${user.displayName} assigned', isSuccess: true);
    }
  }

  Future<void> _unassign(AssignedUser user) async {
    setState(() => _saving = true);
    final updated = await DeviceNotifier.instance.assignUser(
      deviceId: _device.id, userId: user.id, assign: false,
    );
    if (mounted) {
      setState(() {
        _saving = false;
        if (updated != null) _device = updated;
      });
      showAppSnackbar(context, '${user.email.split('@').first} removed', isSuccess: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(title: Text(_device.name)),
      body: _loadingUsers
          ? const LoadingState()
          : Column(children: [
              // Device info
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                          color: AppTheme.lightGray,
                          borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.devices, size: 24, color: AppTheme.darkGray),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(_device.name, style: Theme.of(context).textTheme.titleMedium),
                      Text(_device.id,
                          style: const TextStyle(fontSize: 11,
                              color: AppTheme.mediumGray, fontFamily: 'monospace')),
                      if (_device.location != null && _device.location!.isNotEmpty)
                        Text(_device.location!,
                            style: Theme.of(context).textTheme.bodySmall),
                    ])),
                  ]),
                ),
              ),
              const SizedBox(height: 16),

              // Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(children: [
                  _TabBtn(
                    label: 'Assigned (${_assignedUsers.length})',
                    active: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                  const SizedBox(width: 8),
                  _TabBtn(
                    label: 'Add Users (${_availableUsers.length})',
                    active: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ]),
              ),
              const SizedBox(height: 16),

              // Tab content
              Expanded(
                child: _tab == 0
                    ? _buildAssignedList()
                    : _buildAvailableList(),
              ),
            ]),
    );
  }

  Widget _buildAssignedList() {
    if (_assignedUsers.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline,
        title: 'No Users Assigned',
        subtitle: 'Tap "Add Users" to assign users to this device',
        action: PrimaryButton(
          label: 'Add Users', width: 130,
          onPressed: () => setState(() => _tab = 1),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: _assignedUsers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final u = _assignedUsers[i];
        return AppCard(
          child: Row(children: [
            AppAvatar(name: u.email.split('@').first, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(u.email.split('@').first,
                  style: Theme.of(context).textTheme.titleMedium),
              Text(u.email, style: Theme.of(context).textTheme.bodySmall),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: u.role == 'Admin' ? AppTheme.black : AppTheme.lightGray,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(u.role,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: u.role == 'Admin' ? AppTheme.white : AppTheme.darkGray)),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _saving ? null : () => _unassign(u),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.error.withOpacity(0.3)),
                ),
                child: const Text('Remove',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: AppTheme.error)),
              ),
            ),
          ]),
        ).animate(delay: (i * 40).ms).fadeIn(duration: 250.ms);
      },
    );
  }

  Widget _buildAvailableList() {
    if (_availableUsers.isEmpty) {
      return const EmptyState(
        icon: Icons.people_outline,
        title: 'All Users Assigned',
        subtitle: 'Every registered user is already assigned to this device',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      itemCount: _availableUsers.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final u = _availableUsers[i];
        return AppCard(
          child: Row(children: [
            AppAvatar(name: u.displayName, size: 40),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(u.displayName, style: Theme.of(context).textTheme.titleMedium),
              Text(u.email, style: Theme.of(context).textTheme.bodySmall),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: u.isAdmin ? AppTheme.black : AppTheme.lightGray,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(u.role,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                      color: u.isAdmin ? AppTheme.white : AppTheme.darkGray)),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _saving ? null : () => _assign(u),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.black,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Assign',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                        color: AppTheme.white)),
              ),
            ),
          ]),
        ).animate(delay: (i * 40).ms).fadeIn(duration: 250.ms);
      },
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TabBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.black : AppTheme.lightGray,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: active ? AppTheme.white : AppTheme.darkGray,
            )),
      ),
    );
  }
}
