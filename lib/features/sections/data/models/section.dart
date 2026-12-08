import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-07-section-crud
class Section {
  const Section({
    required this.id,
    required this.academicYearId,
    required this.grade,
    required this.name,
    this.waliKelasId,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int academicYearId;
  final int grade;
  final String name;
  final int? waliKelasId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Section.fromJson(Map<String, dynamic> json) => Section(
    id: requiredInt(json, 'id'),
    academicYearId: requiredInt(json, 'academic_year_id'),
    grade: requiredInt(json, 'grade'),
    name: requiredString(json, 'name'),
    waliKelasId: optionalInt(json, 'wali_kelas_id'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'academic_year_id': academicYearId,
    'grade': grade,
    'name': name,
    'wali_kelas_id': waliKelasId,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
// END TASK task-07-section-crud
