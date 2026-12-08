import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-13-school-bell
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
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final int id;
  final String name;
  final String? day;
  final String time;
  final int durationSeconds;
  final String? scheduleType;
  final DateTime? exceptionDate;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  bool get isRecurring => day != null;

  bool get isOneOff => day == null && exceptionDate != null;

  SchoolBell copyWith({bool? isActive}) => SchoolBell(
    id: id,
    name: name,
    day: day,
    time: time,
    durationSeconds: durationSeconds,
    scheduleType: scheduleType,
    exceptionDate: exceptionDate,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt,
    updatedAt: updatedAt,
    deletedAt: deletedAt,
  );

  factory SchoolBell.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'] ?? json['school_bell'];
    final duration = json['duration_seconds'];
    final exceptionDate = json['exception_date'];

    final invalidKeys = <String>[
      if (idValue == null ||
          (idValue is! int && idValue is! num && idValue is! String))
        'id',
      if (json['name'] is! String) 'name',
      if (json['day'] != null && json['day'] is! String) 'day',
      if (json['time'] is! String) 'time',
      if (duration is! num && duration != null) 'duration_seconds',
      if (json['schedule_type'] is! String && json['schedule_type'] != null)
        'schedule_type',
      if (exceptionDate != null && exceptionDate is! String) 'exception_date',
      if (json['is_active'] is! bool) 'is_active',
    ];

    if (invalidKeys.isNotEmpty) {
      throw FormatException(
        'Data jadwal bel tidak sesuai format API. Key tidak sesuai: ${invalidKeys.join(', ')}.',
      );
    }

    return SchoolBell(
      id: requiredInt({'id': idValue}, 'id'),
      name: json['name'] as String,
      day: json['day'] as String?,
      time: json['time'] as String,
      durationSeconds: duration?.toInt() ?? 0,
      scheduleType: json['schedule_type'] as String?,
      exceptionDate: exceptionDate == null
          ? null
          : DateTime.parse(exceptionDate as String),
      isActive: json['is_active'] as bool,
      createdAt: optionalDateTime(json, 'created_at'),
      updatedAt: optionalDateTime(json, 'updated_at'),
      deletedAt: optionalDateTime(json, 'deleted_at'),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'day': day,
    'time': time,
    'duration_seconds': durationSeconds,
    'schedule_type': scheduleType,
    'exception_date': dateOnly(exceptionDate),
    'is_active': isActive,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'deleted_at': deletedAt?.toIso8601String(),
  };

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
// END TASK task-13-school-bell

// BEGIN TASK task-13-school-bell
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
  final String? scheduleType;
  final DateTime? exceptionDate;
  final bool isActive;

  Map<String, Object?> toJson() => {
    'name': name,
    'day': day,
    'time': time,
    'duration_seconds': durationSeconds,
    'schedule_type': scheduleType,
    'exception_date': dateOnly(exceptionDate),
    'is_active': isActive,
  };
}

// END TASK task-13-school-bell
