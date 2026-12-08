import 'package:teras_admin/features/shared/data/parsers/api_model_parsers.dart';

// BEGIN TASK task-04-student-crud
class Student {
  const Student({
    required this.id,
    required this.namaLengkap,
    this.nis,
    this.asalSekolah,
    this.nisn,
    this.nik,
    this.jenisKelamin,
    this.tempatLahir,
    this.tanggalLahir,
    this.kk,
    this.alamat,
    this.telepon,
    this.ayahNama,
    this.ayahNik,
    this.ayahPendidikan,
    this.ayahPekerjaan,
    this.ayahTempatLahir,
    this.ayahTanggalLahir,
    this.ayahPenghasilan,
    this.ayahTelepon,
    this.ibuNama,
    this.ibuNik,
    this.ibuPendidikan,
    this.ibuPekerjaan,
    this.ibuTempatLahir,
    this.ibuTanggalLahir,
    this.ibuPenghasilan,
    this.ibuTelepon,
    this.waliNama,
    this.waliNik,
    this.waliPendidikan,
    this.waliPekerjaan,
    this.waliTempatLahir,
    this.waliTanggalLahir,
    this.waliPenghasilan,
    this.waliTelepon,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final int id;
  final String namaLengkap;
  final String? nis;
  final String? asalSekolah;
  final String? nisn;
  final String? nik;
  final String? jenisKelamin;
  final String? tempatLahir;
  final DateTime? tanggalLahir;
  final String? kk;
  final String? alamat;
  final String? telepon;
  final String? ayahNama;
  final String? ayahNik;
  final String? ayahPendidikan;
  final String? ayahPekerjaan;
  final String? ayahTempatLahir;
  final DateTime? ayahTanggalLahir;
  final String? ayahPenghasilan;
  final String? ayahTelepon;
  final String? ibuNama;
  final String? ibuNik;
  final String? ibuPendidikan;
  final String? ibuPekerjaan;
  final String? ibuTempatLahir;
  final DateTime? ibuTanggalLahir;
  final String? ibuPenghasilan;
  final String? ibuTelepon;
  final String? waliNama;
  final String? waliNik;
  final String? waliPendidikan;
  final String? waliPekerjaan;
  final String? waliTempatLahir;
  final DateTime? waliTanggalLahir;
  final String? waliPenghasilan;
  final String? waliTelepon;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  factory Student.fromJson(Map<String, dynamic> json) => Student(
    id: requiredInt(json, 'id'),
    namaLengkap: requiredString(json, 'nama_lengkap'),
    nis: optionalString(json, 'nis'),
    asalSekolah: optionalString(json, 'asal_sekolah'),
    nisn: optionalString(json, 'nisn'),
    nik: optionalString(json, 'nik'),
    jenisKelamin: optionalString(json, 'jenis_kelamin'),
    tempatLahir: optionalString(json, 'tempat_lahir'),
    tanggalLahir: optionalDateTime(json, 'tanggal_lahir'),
    kk: optionalString(json, 'kk'),
    alamat: optionalString(json, 'alamat'),
    telepon: optionalString(json, 'telepon'),
    ayahNama: optionalString(json, 'ayah_nama'),
    ayahNik: optionalString(json, 'ayah_nik'),
    ayahPendidikan: optionalString(json, 'ayah_pendidikan'),
    ayahPekerjaan: optionalString(json, 'ayah_pekerjaan'),
    ayahTempatLahir: optionalString(json, 'ayah_tempat_lahir'),
    ayahTanggalLahir: optionalDateTime(json, 'ayah_tanggal_lahir'),
    ayahPenghasilan: optionalString(json, 'ayah_penghasilan'),
    ayahTelepon: optionalString(json, 'ayah_telepon'),
    ibuNama: optionalString(json, 'ibu_nama'),
    ibuNik: optionalString(json, 'ibu_nik'),
    ibuPendidikan: optionalString(json, 'ibu_pendidikan'),
    ibuPekerjaan: optionalString(json, 'ibu_pekerjaan'),
    ibuTempatLahir: optionalString(json, 'ibu_tempat_lahir'),
    ibuTanggalLahir: optionalDateTime(json, 'ibu_tanggal_lahir'),
    ibuPenghasilan: optionalString(json, 'ibu_penghasilan'),
    ibuTelepon: optionalString(json, 'ibu_telepon'),
    waliNama: optionalString(json, 'wali_nama'),
    waliNik: optionalString(json, 'wali_nik'),
    waliPendidikan: optionalString(json, 'wali_pendidikan'),
    waliPekerjaan: optionalString(json, 'wali_pekerjaan'),
    waliTempatLahir: optionalString(json, 'wali_tempat_lahir'),
    waliTanggalLahir: optionalDateTime(json, 'wali_tanggal_lahir'),
    waliPenghasilan: optionalString(json, 'wali_penghasilan'),
    waliTelepon: optionalString(json, 'wali_telepon'),
    createdAt: optionalDateTime(json, 'created_at'),
    updatedAt: optionalDateTime(json, 'updated_at'),
    deletedAt: optionalDateTime(json, 'deleted_at'),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'nama_lengkap': namaLengkap,
    'nis': nis,
    'asal_sekolah': asalSekolah,
    'nisn': nisn,
    'nik': nik,
    'jenis_kelamin': jenisKelamin,
    'tempat_lahir': tempatLahir,
    'tanggal_lahir': dateOnly(tanggalLahir),
    'kk': kk,
    'alamat': alamat,
    'telepon': telepon,
    'ayah_nama': ayahNama,
    'ayah_nik': ayahNik,
    'ayah_pendidikan': ayahPendidikan,
    'ayah_pekerjaan': ayahPekerjaan,
    'ayah_tempat_lahir': ayahTempatLahir,
    'ayah_tanggal_lahir': dateOnly(ayahTanggalLahir),
    'ayah_penghasilan': ayahPenghasilan,
    'ayah_telepon': ayahTelepon,
    'ibu_nama': ibuNama,
    'ibu_nik': ibuNik,
    'ibu_pendidikan': ibuPendidikan,
    'ibu_pekerjaan': ibuPekerjaan,
    'ibu_tempat_lahir': ibuTempatLahir,
    'ibu_tanggal_lahir': dateOnly(ibuTanggalLahir),
    'ibu_penghasilan': ibuPenghasilan,
    'ibu_telepon': ibuTelepon,
    'wali_nama': waliNama,
    'wali_nik': waliNik,
    'wali_pendidikan': waliPendidikan,
    'wali_pekerjaan': waliPekerjaan,
    'wali_tempat_lahir': waliTempatLahir,
    'wali_tanggal_lahir': dateOnly(waliTanggalLahir),
    'wali_penghasilan': waliPenghasilan,
    'wali_telepon': waliTelepon,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'deleted_at': deletedAt?.toIso8601String(),
  };
}
// END TASK task-04-student-crud
