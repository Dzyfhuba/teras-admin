class SchoolBell {
  const SchoolBell({
    required this.id,
    required this.name,
    required this.day,
    required this.time,
    required this.durationSeconds,
    required this.scheduleType,
    required this.exceptionDate,
    required this.isActive,
  });

  final String id;
  final String name;
  final String? day;
  final String time;
  final int durationSeconds;
  final String scheduleType;
  final DateTime? exceptionDate;
  final bool isActive;

  factory SchoolBell.fromJson(Map<String, dynamic> json) {
    final id = json['id'] ?? json['school_bell'];
    final duration = json['duration_seconds'];
    final exceptionDate = json['exception_date'];

    final invalidKeys = <String>[
      if (id == null) 'id',
      if (json['name'] is! String) 'name',
      if (json['day'] != null && json['day'] is! String) 'day',
      if (json['time'] is! String) 'time',
      if (duration is! num && duration != null) 'duration_seconds',
      if (json['schedule_type'] is! String && json['schedule_type'] != null) 'schedule_type',
      if (exceptionDate != null && exceptionDate is! String?) 'exception_date',
      if (json['is_active'] is! bool) 'is_active',
    ];

    if (invalidKeys.isNotEmpty) {
      throw FormatException('Data jadwal bel tidak sesuai format API. Key tidak sesuai: ${invalidKeys.join(', ')}.');
    }

    return SchoolBell(
      id: id.toString(),
      name: json['name'] as String,
      day: json['day'] as String?,
      time: json['time'] as String,
      durationSeconds: duration?.toInt() ?? 0,
      scheduleType: json['schedule_type'] as String? ?? 'default',
      exceptionDate: exceptionDate == null ? null : DateTime.parse(exceptionDate as String),
      isActive: json['is_active'] as bool,
    );
  }

  SchoolBellInput toInput() => SchoolBellInput(
    name: name,
    day: day,
    time: time,
    durationSeconds: durationSeconds,
    scheduleType: scheduleType,
    exceptionDate: exceptionDate,
    isActive: isActive,
  );
}

class SchoolBellInput {
  const SchoolBellInput({
    required this.name,
    required this.day,
    required this.time,
    required this.durationSeconds,
    required this.scheduleType,
    required this.exceptionDate,
    required this.isActive,
  });

  final String name;
  final String? day;
  final String time;
  final int durationSeconds;
  final String scheduleType;
  final DateTime? exceptionDate;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'name': name,
    'day': day,
    'time': time,
    'duration_seconds': durationSeconds,
    'schedule_type': scheduleType,
    'exception_date': exceptionDate == null ? null : _dateOnly(exceptionDate!),
    'is_active': isActive,
  };
}

String _dateOnly(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
