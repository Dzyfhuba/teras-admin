import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-08-student-section
class StudentSection {
  const StudentSection({
    required this.id,
    required this.studentId,
    this.sectionId,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int studentId;
  final int? sectionId;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory StudentSection.fromJson(Map<String, dynamic> json) => StudentSection(
    id: requiredInt(json, 'id'),
    studentId: requiredInt(json, 'student_id'),
    sectionId: optionalInt(json, 'section_id'),
    status: optionalString(json, 'status'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'student_id': studentId,
    'section_id': sectionId,
    'status': status,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
// END TASK task-08-student-section
