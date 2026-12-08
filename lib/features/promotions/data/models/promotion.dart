import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-10-promotion-status
class Promotion {
  const Promotion({
    required this.id,
    required this.sourceAcademicYearId,
    required this.targetAcademicYearId,
    this.sourceSectionId,
    this.targetSectionId,
    this.employeeId,
    required this.status,
    this.notes,
    this.processedAt,
    this.undoneAt,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int sourceAcademicYearId;
  final int targetAcademicYearId;
  final int? sourceSectionId;
  final int? targetSectionId;
  final int? employeeId;
  final String status;
  final String? notes;
  final DateTime? processedAt;
  final DateTime? undoneAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Promotion.fromJson(Map<String, dynamic> json) => Promotion(
    id: requiredInt(json, 'id'),
    sourceAcademicYearId: requiredInt(json, 'source_academic_year_id'),
    targetAcademicYearId: requiredInt(json, 'target_academic_year_id'),
    sourceSectionId: optionalInt(json, 'source_section_id'),
    targetSectionId: optionalInt(json, 'target_section_id'),
    employeeId: optionalInt(json, 'employee_id'),
    status: requiredString(json, 'status'),
    notes: optionalString(json, 'notes'),
    processedAt: optionalDateTime(json, 'processed_at'),
    undoneAt: optionalDateTime(json, 'undone_at'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'source_academic_year_id': sourceAcademicYearId,
    'target_academic_year_id': targetAcademicYearId,
    'source_section_id': sourceSectionId,
    'target_section_id': targetSectionId,
    'employee_id': employeeId,
    'status': status,
    'notes': notes,
    'processed_at': processedAt?.toIso8601String(),
    'undone_at': undoneAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
// END TASK task-10-promotion-status
