import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-11-promotion-execution
class PromotionItem {
  const PromotionItem({
    required this.id,
    required this.promotionId,
    required this.studentId,
    this.sourceStudentSectionId,
    this.createdStudentSectionId,
    this.targetSectionId,
    required this.action,
    required this.status,
    this.previousStatus,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final int promotionId;
  final int studentId;
  final int? sourceStudentSectionId;
  final int? createdStudentSectionId;
  final int? targetSectionId;
  final String action;
  final String status;
  final String? previousStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory PromotionItem.fromJson(Map<String, dynamic> json) => PromotionItem(
    id: requiredInt(json, 'id'),
    promotionId: requiredInt(json, 'promotion_id'),
    studentId: requiredInt(json, 'student_id'),
    sourceStudentSectionId: optionalInt(json, 'source_student_section_id'),
    createdStudentSectionId: optionalInt(json, 'created_student_section_id'),
    targetSectionId: optionalInt(json, 'target_section_id'),
    action: requiredString(json, 'action'),
    status: requiredString(json, 'status'),
    previousStatus: optionalString(json, 'previous_status'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'promotion_id': promotionId,
    'student_id': studentId,
    'source_student_section_id': sourceStudentSectionId,
    'created_student_section_id': createdStudentSectionId,
    'target_section_id': targetSectionId,
    'action': action,
    'status': status,
    'previous_status': previousStatus,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
// END TASK task-11-promotion-execution
