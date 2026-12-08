import 'package:flutter_test/flutter_test.dart';
import 'package:teras_admin/features/students/data/models/student_import_result.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';
import 'package:teras_admin/features/students/data/models/student.dart';

// BEGIN TASK task-14-testing-integration
void main() {
  test('Student maps database snake_case fields and date columns', () {
    final student = Student.fromJson({
      'id': 42,
      'nama_lengkap': 'Siswa Contoh',
      'nis': '001',
      'nisn': null,
      'tanggal_lahir': '2015-03-04',
      'ayah_tanggal_lahir': null,
      'created_at': '2026-12-01T10:00:00.000000Z',
    });

    expect(student.id, 42);
    expect(student.tanggalLahir, DateTime(2015, 3, 4));
    expect(student.toJson()['nama_lengkap'], 'Siswa Contoh');
    expect(student.toJson()['tanggal_lahir'], '2015-03-04');
  });

  test('SchoolBell preserves nullable database fields and integer ID', () {
    final bell = SchoolBell.fromJson({
      'id': 7,
      'name': 'Bel Masuk',
      'day': 'senin',
      'time': '07:00',
      'duration_seconds': 0,
      'schedule_type': null,
      'exception_date': null,
      'is_active': true,
    });

    expect(bell.id, 7);
    expect(bell.scheduleType, isNull);
    expect(bell.toJson()['schedule_type'], isNull);
  });

  test('student import result reads the API summary and row errors', () {
    final result = StudentImportResult.fromJson({
      'imported': 3,
      'skipped': 1,
      'failed': 1,
      'errors': [
        {'sheet': '1 Al Fajr', 'row': 5, 'reason': 'Nama lengkap wajib diisi.'},
      ],
    });

    expect(result.imported, 3);
    expect(result.skipped, 1);
    expect(result.failed, 1);
    expect(result.errors.single.sheet, '1 Al Fajr');
    expect(result.errors.single.row, 5);
  });
}
// END TASK task-14-testing-integration
