import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-02-auth-response
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: requiredInt(json, 'id'),
    name: requiredString(json, 'name'),
    email: requiredString(json, 'email'),
    role: requiredString(json, 'role'),
    emailVerifiedAt: optionalDateTime(json, 'email_verified_at'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'email_verified_at': emailVerifiedAt?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
// END TASK task-02-auth-response
