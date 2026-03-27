// lib/screens/user/user_timetable_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../models/device_model.dart';
import '../../services/timetable_service.dart';
import '../../services/device_notifier.dart';
import '../../widgets/app_widgets.dart';

class UserTimetableScreen extends StatefulWidget {
  final DeviceModel? device;
  const UserTimetableScreen({super.key, this.device});
  @override
  State<UserTimetableScreen> createState() => _UserTimetableScreenState();
}

class _UserTimetableScreenState extends State<UserTimetableScreen> {
  List<DeviceModel> _devices    = [];
  String?           _selectedId;
  TimetableDoc?     _doc;
  bool _loadingDevices = true;
  bool _loadingTT      = false;

  final List<String> _days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];

  String get _todayName {
    const names = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    return names[DateTime.now().weekday - 1];
  }

  late String _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _todayName;
    _selectedId  = widget.device?.id;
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
    if (!mounted) return;
    final devices = DeviceNotifier.instance.devices;
    final stillExists = _selectedId != null && devices.any((d) => d.id == _selectedId);
    final newId = _selectedId != null && stillExists ? _selectedId
        : (devices.isNotEmpty ? devices.first.id : null);
    setState(() { _devices = devices; _selectedId = newId; _loadingDevices = false; });
    if (newId != null && _doc == null) _loadTimetable(newId);
  }

  Future<void> _loadTimetable(String id) async {
    setState(() => _loadingTT = true);
    final r = await TimetableService.getTimetable(id);
    if (mounted) setState(() { _doc = r.data; _loadingTT = false; });
  }

  List<TimetableEntry> get _entries =>
      (_doc?.entries ?? [])
          .where((e) => e.day == _selectedDay)
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  @override
  Widget build(BuildContext context) {
    if (_loadingDevices) return const Scaffold(body: LoadingState());

    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(title: const Text('Schedule')),
      body: _devices.isEmpty
          ? const EmptyState(
              icon: Icons.devices_other,
              title: 'No Devices',
              subtitle: 'Ask your admin to add a device',
            )
          : Column(children: [
              // Device picker — only show if multiple devices
              if (_devices.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                        color: AppTheme.lightGray,
                        borderRadius: BorderRadius.circular(12)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedId,
                        items: _devices.map((d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(d.name,
                                  style: Theme.of(context).textTheme.titleMedium),
                            )).toList(),
                        onChanged: (id) {
                          if (id == null || id == _selectedId) return;
                          setState(() { _selectedId = id; _doc = null; });
                          _loadTimetable(id);
                        },
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              // Day tabs
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: _days.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final day     = _days[i];
                    final sel     = day == _selectedDay;
                    final isToday = day == _todayName;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDay = day),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: sel ? AppTheme.black : AppTheme.lightGray,
                          borderRadius: BorderRadius.circular(10),
                          border: isToday && !sel
                              ? Border.all(color: AppTheme.mediumGray, width: 1.5)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(day.substring(0, 3),
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600,
                                color: sel ? AppTheme.white
                                    : isToday ? AppTheme.black
                                    : AppTheme.darkGray)),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(children: [
                  Text('$_selectedDay  ·  ${_entries.length} classes',
                      style: Theme.of(context).textTheme.bodySmall),
                ]),
              ),
              Expanded(
                child: _loadingTT
                    ? const LoadingState()
                    : _entries.isEmpty
                        ? EmptyState(
                            icon: Icons.event_available_outlined,
                            title: 'No Classes',
                            subtitle: 'No schedule for $_selectedDay',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                            itemCount: _entries.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) =>
                                _TimetableCard(entry: _entries[i])
                                    .animate(delay: (i * 60).ms)
                                    .fadeIn(duration: 300.ms),
                          ),
              ),
            ]),
    );
  }
}

class _TimetableCard extends StatelessWidget {
  final TimetableEntry entry;
  const _TimetableCard({required this.entry});

  bool get _isNow {
    final now    = TimeOfDay.now();
    final start  = _parse(entry.startTime);
    final end    = _parse(entry.endTime);
    if (start == null || end == null) return false;
    final nowM   = now.hour * 60 + now.minute;
    final startM = start.hour * 60 + start.minute;
    final endM   = end.hour * 60 + end.minute;
    return nowM >= startM && nowM <= endM;
  }

  TimeOfDay? _parse(String t) {
    try {
      final p = t.split(':');
      return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
    } catch (_) { return null; }
  }

  @override
  Widget build(BuildContext context) {
    final now = _isNow;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: now ? AppTheme.black : AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: now ? AppTheme.black : AppTheme.divider),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        SizedBox(
          width: 56,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(entry.startTime,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,
                    color: now ? AppTheme.white : AppTheme.black)),
            Text(entry.endTime,
                style: TextStyle(fontSize: 12,
                    color: now ? Colors.white54 : AppTheme.darkGray)),
          ]),
        ),
        Container(width: 1, height: 40,
            color: now ? Colors.white24 : AppTheme.divider),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.subject,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,
                  color: now ? AppTheme.white : AppTheme.black)),
          if (entry.teacher != null || entry.room != null)
            Text(
              [if (entry.teacher != null) entry.teacher!,
               if (entry.room != null) entry.room!].join(' · '),
              style: TextStyle(fontSize: 12,
                  color: now ? Colors.white54 : AppTheme.darkGray),
            ),
        ])),
        if (now)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(6)),
            child: const Text('NOW',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                    color: AppTheme.white, letterSpacing: 0.5)),
          ),
      ]),
    );
  }
}
