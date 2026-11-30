import 'package:flutter_test/flutter_test.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';

void main() {
  test('serializes a daily bell with the API payload fields', () {
    final bell = SchoolBellInput(
      name: 'Bel Harian Senin - Sesi 1',
      day: 'senin',
      time: '07:00',
      durationSeconds: 0,
      scheduleType: 'masuk',
      exceptionDate: null,
      isActive: true,
    );

    expect(bell.toJson(), {
      'name': 'Bel Harian Senin - Sesi 1',
      'day': 'senin',
      'time': '07:00',
      'duration_seconds': 0,
      'schedule_type': 'masuk',
      'exception_date': null,
      'is_active': true,
    });
  });

  test('serializes exception dates as date-only strings', () {
    final bell = SchoolBellInput(
      name: 'Bel pengecualian',
      day: 'senin',
      time: '07:00',
      durationSeconds: 0,
      scheduleType: 'masuk',
      exceptionDate: DateTime(2026, 11, 30, 13, 45),
      isActive: true,
    );

    expect(bell.toJson()['exception_date'], '2026-11-30');
  });
}
