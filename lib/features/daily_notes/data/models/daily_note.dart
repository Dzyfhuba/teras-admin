import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-12-daily-notes
class DailyNote {
  const DailyNote({
    required this.id,
    this.studentId,
    this.sectionId,
    this.employeeId,
    this.academicYearId,
    required this.date,
    this.title,
    required this.content,
    this.category,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final int id;
  final int? studentId;
  final int? sectionId;
  final int? employeeId;
  final int? academicYearId;
  final DateTime date;
  final String? title;
  final String content;
  final String? category;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  factory DailyNote.fromJson(Map<String, dynamic> json) => DailyNote(
    id: requiredInt(json, 'id'),
    studentId: optionalInt(json, 'student_id'),
    sectionId: optionalInt(json, 'section_id'),
    employeeId: optionalInt(json, 'employee_id'),
    academicYearId: optionalInt(json, 'academic_year_id'),
    date:
        optionalDateTime(json, 'date') ??
        (throw const FormatException('Field "date" wajib ada.')),
    title: optionalString(json, 'title'),
    content: requiredString(json, 'content'),
    category: optionalString(json, 'category'),
    status: optionalString(json, 'status'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
    deletedAt: optionalDateTime(json, 'deleted_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'student_id': studentId,
    'section_id': sectionId,
    'employee_id': employeeId,
    'academic_year_id': academicYearId,
    'date': dateOnly(date),
    'title': title,
    'content': content,
    'category': category,
    'status': status,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'deleted_at': deletedAt?.toIso8601String(),
  };
}
// END TASK task-12-daily-notes
