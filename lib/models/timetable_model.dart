// lib/models/timetable_model.dart
// Backend Timetable shape: { _id, deviceId, columns: [...], rows: [...] }
// columns = list of day/period header strings
// rows    = list of objects (each row is a period/subject)

class TimetableDoc {
  final String? id;
  final String deviceId;
  final List<String> columns;
  final List<Map<String, dynamic>> rows;

  TimetableDoc({
    this.id,
    required this.deviceId,
    required this.columns,
    required this.rows,
  });

  factory TimetableDoc.fromJson(Map<String, dynamic> json) {
    return TimetableDoc(
      id:       json['_id']?.toString() ?? json['id']?.toString(),
      deviceId: json['deviceId']?.toString() ?? '',
      columns:  json['columns'] != null
          ? List<String>.from(json['columns'].map((e) => e.toString()))
          : [],
      rows: json['rows'] != null
          ? List<Map<String, dynamic>>.from(
              json['rows'].map((e) => Map<String, dynamic>.from(e)))
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'columns':  columns,
        'rows':     rows,
      };

  // Derived helpers for display — build TimetableEntry list from rows
  List<TimetableEntry> get entries {
    final result = <TimetableEntry>[];
    for (final row in rows) {
      final day         = row['day']?.toString() ?? '';
      final startTime   = row['startTime']?.toString() ?? row['start_time']?.toString() ?? '';
      final endTime     = row['endTime']?.toString() ?? row['end_time']?.toString() ?? '';
      final subject     = row['subject']?.toString() ?? row['title']?.toString() ?? '';
      final teacher     = row['teacher']?.toString();
      final room        = row['room']?.toString();
      result.add(TimetableEntry(
        id:        row['_id']?.toString() ?? '',
        deviceId:  deviceId,
        day:       day,
        startTime: startTime,
        endTime:   endTime,
        subject:   subject,
        teacher:   teacher,
        room:      room,
      ));
    }
    return result;
  }

  // Returns a placeholder so screens never show empty on first load
  static TimetableDoc placeholder(String deviceId) => TimetableDoc(
        deviceId: deviceId,
        columns:  ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
        rows: [
          {'day': 'Monday',    'startTime': '08:00', 'endTime': '09:00', 'subject': 'Mathematics',  'teacher': 'Mr. Johnson',  'room': 'Room 101'},
          {'day': 'Monday',    'startTime': '09:15', 'endTime': '10:15', 'subject': 'Physics',       'teacher': 'Ms. Carter',   'room': 'Room 102'},
          {'day': 'Monday',    'startTime': '10:30', 'endTime': '11:30', 'subject': 'English',       'teacher': 'Mrs. Williams','room': 'Room 103'},
          {'day': 'Tuesday',   'startTime': '08:00', 'endTime': '09:00', 'subject': 'Chemistry',     'teacher': 'Dr. Brown',    'room': 'Lab 1'},
          {'day': 'Tuesday',   'startTime': '09:15', 'endTime': '10:15', 'subject': 'Computer Sci',  'teacher': 'Mr. Davis',    'room': 'Computer Lab'},
          {'day': 'Wednesday', 'startTime': '08:00', 'endTime': '09:00', 'subject': 'Biology',       'teacher': 'Ms. Green',    'room': 'Lab 2'},
          {'day': 'Thursday',  'startTime': '10:30', 'endTime': '11:30', 'subject': 'History',       'teacher': 'Mr. Wilson',   'room': 'Room 201'},
          {'day': 'Friday',    'startTime': '08:00', 'endTime': '09:00', 'subject': 'Mathematics',   'teacher': 'Mr. Johnson',  'room': 'Room 101'},
        ],
      );
}

// Flat entry used by the timetable screen widgets
class TimetableEntry {
  final String id;
  final String deviceId;
  final String day;
  final String startTime;
  final String endTime;
  final String subject;
  final String? teacher;
  final String? room;

  TimetableEntry({
    required this.id,
    required this.deviceId,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.subject,
    this.teacher,
    this.room,
  });

  String get title => subject;
}
