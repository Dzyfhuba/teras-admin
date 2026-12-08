import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-03-academic-year
class AcademicYear {
  const AcademicYear({
    required this.id,
    required this.name,
    required this.dateStart,
    required this.dateEnd,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final int id;
  final String name;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  factory AcademicYear.fromJson(Map<String, dynamic> json) => AcademicYear(
    id: requiredInt(json, 'id'),
    name: requiredString(json, 'name'),
    dateStart: optionalDateTime(json, 'date_start'),
    dateEnd: optionalDateTime(json, 'date_end'),
    isActive: requiredBool(json, 'is_active'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
    deletedAt: optionalDateTime(json, 'deleted_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'date_start': dateOnly(dateStart),
    'date_end': dateOnly(dateEnd),
    'is_active': isActive,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'deleted_at': deletedAt?.toIso8601String(),
  };
}
// END TASK task-03-academic-year
