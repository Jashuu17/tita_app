// lib/screens/admin/admin_timetable_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../constants/app_theme.dart';
import '../../models/timetable_model.dart';
import '../../models/device_model.dart';
import '../../services/timetable_service.dart';
import '../../services/device_service.dart';
import '../../services/device_notifier.dart';
import '../../widgets/app_widgets.dart';

class AdminTimetableScreen extends StatefulWidget {
  const AdminTimetableScreen({super.key});
  @override
  State<AdminTimetableScreen> createState() => _AdminTimetableScreenState();
}

class _AdminTimetableScreenState extends State<AdminTimetableScreen> {
  List<DeviceModel> _devices    = [];
  String?           _selectedId;
  TimetableDoc?     _doc;
  String _selectedDay = 'Monday';
  bool _loading = true;

  final List<String> _days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];

  DeviceModel? get _selected => _selectedId == null ? null
      : _devices.firstWhere((d) => d.id == _selectedId, orElse: () => _devices.first);

  @override
  void initState() {
    super.initState();
    DeviceNotifier.instance.addListener(_onDevicesChanged);
    if (!DeviceNotifier.instance.loaded) {
      DeviceNotifier.instance.load();
    } else {
      _onDevicesChanged();
    }
  }

  @override
  void dispose() {
    DeviceNotifier.instance.removeListener(_onDevicesChanged);
    super.dispose();
  }

  void _onDevicesChanged() {
    if (!mounted) return;
    final devices = DeviceNotifier.instance.devices;
    final stillExists = _selectedId != null && devices.any((d) => d.id == _selectedId);
    final newId = stillExists ? _selectedId
        : (devices.isNotEmpty ? devices.first.id : null);
    setState(() { _devices = devices; _selectedId = newId; });
    if (newId != null) _loadTimetable(newId);
    else setState(() => _loading = false);
  }

  Future<void> _loadDevices() async {
    await DeviceNotifier.instance.load();
  }

  Future<void> _loadTimetable(String deviceId) async {
    setState(() => _loading = true);
    final r = await TimetableService.getTimetable(deviceId);
    if (mounted) setState(() { _doc = r.data; _loading = false; });
  }

  Future<void> _onDeviceChanged(String? id) async {
    if (id == null || id == _selectedId) return;
    setState(() { _selectedId = id; _doc = null; });
    await _loadTimetable(id);
  }

  List<TimetableEntry> get _entries =>
      (_doc?.entries ?? [])
          .where((e) => e.day == _selectedDay)
          .toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));

  void _showAddEntry() {
    if (_selectedId == null) {
      showAppSnackbar(context, 'Add a device first', isError: true);
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _AddEntrySheet(
        deviceId:   _selectedId!,
        defaultDay: _selectedDay,
        currentDoc: _doc,
        onAdded:    _loadDevices,
      ),
    );
  }

  Future<void> _deleteEntry(TimetableEntry entry) async {
    final ok = await showConfirmDialog(context,
        title: 'Delete Entry',
        message: 'Remove "${entry.subject}"?',
        confirmLabel: 'Delete', destructive: true);
    if (ok != true || _doc == null || _selectedId == null) return;

    final newRows = <Map<String, dynamic>>[
      ..._doc!.rows
          .where((r) => !(r['day'] == entry.day &&
              r['startTime'] == entry.startTime &&
              r['subject'] == entry.subject))
          .map((r) => Map<String, dynamic>.from(r))
    ];
    final result = await TimetableService.saveTimetable(
        deviceId: _selectedId!, columns: _doc!.columns, rows: newRows);
    if (!mounted) return;
    if (result.success) {
      showAppSnackbar(context, 'Entry deleted', isSuccess: true);
      setState(() => _doc = result.data);
    } else {
      showAppSnackbar(context, result.error ?? 'Failed', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      appBar: AppBar(
        title: const Text('Timetable'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _showAddEntry,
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
      body: _loading
          ? const LoadingState()
          : _devices.isEmpty
              ? const EmptyState(
                  icon: Icons.devices_other,
                  title: 'No Devices',
                  subtitle: 'Add a device from the Devices tab first',
                )
              : Column(children: [
                  // Device picker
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
                          onChanged: _onDeviceChanged,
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
                        final sel = _days[i] == _selectedDay;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedDay = _days[i]),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: sel ? AppTheme.black : AppTheme.lightGray,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(_days[i].substring(0, 3),
                                style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: sel ? AppTheme.white : AppTheme.darkGray)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _entries.isEmpty
                        ? EmptyState(
                            icon: Icons.calendar_today_outlined,
                            title: 'No Entries',
                            subtitle: 'Add entries for $_selectedDay',
                            action: PrimaryButton(
                                label: 'Add Entry',
                                onPressed: _showAddEntry,
                                width: 140),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                            itemCount: _entries.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _TimetableCard(
                              entry:    _entries[i],
                              onDelete: () => _deleteEntry(_entries[i]),
                            ).animate(delay: (i * 60).ms).fadeIn(duration: 300.ms),
                          ),
                  ),
                ]),
    );
  }
}

class _TimetableCard extends StatelessWidget {
  final TimetableEntry entry;
  final VoidCallback onDelete;
  const _TimetableCard({required this.entry, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.startTime,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          Text(entry.endTime,
              style: const TextStyle(fontSize: 12, color: AppTheme.darkGray)),
        ]),
        const SizedBox(width: 16),
        Container(width: 1, height: 40, color: AppTheme.divider),
        const SizedBox(width: 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(entry.subject, style: Theme.of(context).textTheme.titleMedium),
          if (entry.teacher != null || entry.room != null)
            Text(
              [if (entry.teacher != null) entry.teacher!,
               if (entry.room != null) entry.room!].join(' · '),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ])),
        GestureDetector(
          onTap: onDelete,
          child: const Icon(Icons.delete_outline, size: 18, color: AppTheme.mediumGray),
        ),
      ]),
    );
  }
}

class _AddEntrySheet extends StatefulWidget {
  final String deviceId;
  final String defaultDay;
  final TimetableDoc? currentDoc;
  final VoidCallback onAdded;
  const _AddEntrySheet({
    required this.deviceId, required this.defaultDay,
    required this.currentDoc, required this.onAdded,
  });
  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  final _formKey     = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _teacherCtrl = TextEditingController();
  final _roomCtrl    = TextEditingController();
  final _startCtrl   = TextEditingController();
  final _endCtrl     = TextEditingController();
  late String _day;
  bool _loading = false;

  final List<String> _days = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday'];

  @override
  void initState() { super.initState(); _day = widget.defaultDay; }

  @override
  void dispose() {
    _subjectCtrl.dispose(); _teacherCtrl.dispose();
    _roomCtrl.dispose(); _startCtrl.dispose(); _endCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.black)),
        child: child!,
      ),
    );
    if (t != null && mounted) {
      ctrl.text =
          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final newRow = <String, dynamic>{
      'day':       _day,
      'startTime': _startCtrl.text.trim(),
      'endTime':   _endCtrl.text.trim(),
      'subject':   _subjectCtrl.text.trim(),
      'teacher':   _teacherCtrl.text.trim(),
      'room':      _roomCtrl.text.trim(),
    };

    final cols = widget.currentDoc?.columns ??
        ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
    final rows = <Map<String, dynamic>>[
      ...(widget.currentDoc?.rows ?? [])
          .map((r) => Map<String, dynamic>.from(r as Map)),
      newRow,
    ];

    final result = await TimetableService.saveTimetable(
      deviceId: widget.deviceId,
      columns:  cols,
      rows:     rows,
    );

    if (!mounted) return;
    setState(() => _loading = false);
    if (result.success) {
      Navigator.pop(context);
      widget.onAdded();
      showAppSnackbar(context, 'Entry saved', isSuccess: true);
    } else {
      showAppSnackbar(context, result.error ?? 'Failed to save', isError: true);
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
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                    color: AppTheme.mediumGray,
                    borderRadius: BorderRadius.circular(2)),
              )),
              Text('Add Timetable Entry',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _day,
                decoration: InputDecoration(
                  labelText: 'Day',
                  filled: true, fillColor: AppTheme.lightGray,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
                items: _days.map((d) =>
                    DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (v) { if (v != null) setState(() => _day = v); },
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Subject *', hint: 'e.g., Mathematics',
                controller: _subjectCtrl,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Subject is required' : null,
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: AppTextField(
                  label: 'Start Time *', hint: '08:00',
                  controller: _startCtrl, readOnly: true,
                  onTap: () => _pickTime(_startCtrl),
                  suffixIcon: const Icon(Icons.access_time, size: 16),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                )),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(
                  label: 'End Time *', hint: '09:00',
                  controller: _endCtrl, readOnly: true,
                  onTap: () => _pickTime(_endCtrl),
                  suffixIcon: const Icon(Icons.access_time, size: 16),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                )),
              ]),
              const SizedBox(height: 12),
              AppTextField(label: 'Teacher (optional)', hint: 'Mr. Johnson',
                  controller: _teacherCtrl),
              const SizedBox(height: 12),
              AppTextField(label: 'Room (optional)', hint: 'Room 101',
                  controller: _roomCtrl),
              const SizedBox(height: 28),
              PrimaryButton(
                  label: 'Save Entry', onPressed: _submit, isLoading: _loading),
            ],
          ),
        ),
      ),
    );
  }
}
