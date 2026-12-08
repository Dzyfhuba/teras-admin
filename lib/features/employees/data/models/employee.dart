import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-09-employee-crud
class Employee {
  const Employee({
    required this.id,
    required this.namaLengkap,
    this.userId,
    this.titleDepan,
    this.titleBelakang,
    this.category,
    this.nik,
    this.nip,
    this.nuptk,
    this.niy,
    this.jenisKelamin,
    this.tempatLahir,
    this.tanggalLahir,
    this.alamat,
    this.telepon,
    this.pendidikanTerakhir,
    this.jabatan,
    this.tmtJabatan,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final int id;
  final int? userId;
  final String namaLengkap;
  final String? titleDepan;
  final String? titleBelakang;
  final String? category;
  final String? nik;
  final String? nip;
  final String? nuptk;
  final String? niy;
  final String? jenisKelamin;
  final String? tempatLahir;
  final DateTime? tanggalLahir;
  final String? alamat;
  final String? telepon;
  final String? pendidikanTerakhir;
  final String? jabatan;
  final DateTime? tmtJabatan;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
    id: requiredInt(json, 'id'),
    userId: optionalInt(json, 'user_id'),
    namaLengkap: requiredString(json, 'nama_lengkap'),
    titleDepan: optionalString(json, 'title_depan'),
    titleBelakang: optionalString(json, 'title_belakang'),
    category: optionalString(json, 'category'),
    nik: optionalString(json, 'nik'),
    nip: optionalString(json, 'nip'),
    nuptk: optionalString(json, 'nuptk'),
    niy: optionalString(json, 'niy'),
    jenisKelamin: optionalString(json, 'jenis_kelamin'),
    tempatLahir: optionalString(json, 'tempat_lahir'),
    tanggalLahir: optionalDateTime(json, 'tanggal_lahir'),
    alamat: optionalString(json, 'alamat'),
    telepon: optionalString(json, 'telepon'),
    pendidikanTerakhir: optionalString(json, 'pendidikan_terakhir'),
    jabatan: optionalString(json, 'jabatan'),
    tmtJabatan: optionalDateTime(json, 'tmt_jabatan'),
    isActive: requiredBool(json, 'is_active'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
    deletedAt: optionalDateTime(json, 'deleted_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'user_id': userId,
    'nama_lengkap': namaLengkap,
    'title_depan': titleDepan,
    'title_belakang': titleBelakang,
    'category': category,
    'nik': nik,
    'nip': nip,
    'nuptk': nuptk,
    'niy': niy,
    'jenis_kelamin': jenisKelamin,
    'tempat_lahir': tempatLahir,
    'tanggal_lahir': dateOnly(tanggalLahir),
    'alamat': alamat,
    'telepon': telepon,
    'pendidikan_terakhir': pendidikanTerakhir,
    'jabatan': jabatan,
    'tmt_jabatan': dateOnly(tmtJabatan),
    'is_active': isActive,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'deleted_at': deletedAt?.toIso8601String(),
  };
}
// END TASK task-09-employee-crud
