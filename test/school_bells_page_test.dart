import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';
import 'package:teras_admin/features/school_bells/data/repositories/school_bell_repository.dart';
import 'package:teras_admin/features/school_bells/presentation/pages/school_bells_page.dart';

void main() {
  testWidgets('mobile agenda and full-screen editor fit a narrow viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SchoolBellsPage(repository: _FakeRepository())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bel Sekolah'), findsOneWidget);
    expect(find.text('Tidak ada jadwal bel pada tanggal ini.'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Nama jadwal'), findsOneWidget);
    expect(find.text('Pola jadwal'), findsOneWidget);
    expect(find.text('Berulang'), findsOneWidget);
    await tester.tap(find.text('Tanggal khusus'));
    await tester.pumpAndSettle();
    expect(find.text('Tanggal'), findsOneWidget);
    await tester.tap(find.text('Berulang'));
    await tester.pumpAndSettle();
    expect(find.text('Hari'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day takes precedence over exception date and can be toggled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    final repository = _FakeRepository(
      bells: [
        SchoolBell(
          id: 1,
          name: 'Jadwal berulang',
          day: _dayName(today.weekday),
          time: '07:00',
          durationSeconds: 0,
          scheduleType: 'masuk',
          exceptionDate: today.subtract(const Duration(days: 3)),
          isActive: true,
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SchoolBellsPage(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jadwal berulang'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(repository.lastUpdated?.day, _dayName(today.weekday));
    expect(repository.lastUpdated?.exceptionDate, isNotNull);
    expect(repository.lastUpdated?.isActive, isFalse);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('one-off events only appear in the exceptions filter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SchoolBellsPage(
            repository: _FakeRepository(
              bells: [
                SchoolBell(
                  id: 2,
                  name: 'Jadwal khusus',
                  day: null,
                  time: '08:00',
                  durationSeconds: 0,
                  scheduleType: 'istirahat',
                  exceptionDate: today,
                  isActive: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jadwal khusus'), findsNothing);
    await tester.tap(find.text('Pengecualian'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal khusus'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('month date opens its week and briefly highlights the day', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1260, 690);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    final monthCellKey = ValueKey(
      'month-day-${today.year}-${today.month}-${today.day}',
    );
    final weekDayKey = ValueKey(
      'week-day-${today.year}-${today.month}-${today.day}',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Teras Admin')),
          body: Row(
            children: [
              const SizedBox(width: 288),
              const VerticalDivider(width: 1),
              Expanded(
                child: SchoolBellsPage(
                  repository: _FakeRepository(
                    bells: [
                      SchoolBell(
                        id: 4,
                        name: 'Jadwal untuk hari terpilih',
                        day: _dayName(today.weekday),
                        time: '07:00',
                        durationSeconds: 0,
                        scheduleType: 'masuk',
                        exceptionDate: null,
                        isActive: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 jadwal'), findsWidgets);
    await tester.tap(find.byKey(monthCellKey));
    await tester.pump();

    expect(find.byKey(weekDayKey), findsOneWidget);
    expect(find.text('Jadwal untuk hari terpilih'), findsOneWidget);
    final theme = Theme.of(tester.element(find.byKey(weekDayKey)));
    Color? highlightColor() {
      final decoration = tester
          .widget<AnimatedContainer>(find.byKey(weekDayKey))
          .decoration;
      return decoration is BoxDecoration ? decoration.color : null;
    }

    expect(highlightColor(), theme.colorScheme.primary);

    await tester.pump(const Duration(milliseconds: 400));
    expect(highlightColor(), theme.colorScheme.primaryContainer);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(highlightColor(), theme.colorScheme.primaryContainer);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop keeps calendar view controls available', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SchoolBellsPage(
            repository: _FakeRepository(
              bells: [
                SchoolBell(
                  id: 3,
                  name: 'Jadwal desktop',
                  day: _dayName(today.weekday),
                  time: '07:00',
                  durationSeconds: 0,
                  scheduleType: 'masuk',
                  exceptionDate: null,
                  isActive: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bulan'), findsOneWidget);
    expect(find.text('Minggu'), findsOneWidget);
    expect(find.text('Hari'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Minggu'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal desktop'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Hari'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal desktop'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeRepository extends SchoolBellRepository {
  _FakeRepository({this.bells = const []}) : super(dio: Dio());

  final List<SchoolBell> bells;
  SchoolBellInput? lastUpdated;

  @override
  Future<List<SchoolBell>> getAll() async => bells;

  @override
  Future<void> update(int id, SchoolBellInput bell) async {
    lastUpdated = bell;
  }
}

String _dayName(int weekday) => const [
  'senin',
  'selasa',
  'rabu',
  'kamis',
  'jumat',
  'sabtu',
  'minggu',
][weekday - 1];
