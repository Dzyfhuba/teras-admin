import 'package:calendar_view/calendar_view.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teras_admin/features/school_bells/data/models/school_bell.dart';
import 'package:teras_admin/features/school_bells/data/repositories/school_bell_repository.dart';
import 'package:teras_admin/features/school_bells/presentation/pages/school_bells_page.dart';

void main() {
  testWidgets('shows bell tabs and supports month, week, and day views', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SchoolBellsPage(repository: _FakeSchoolBellRepository()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Harian'), findsOneWidget);
    expect(find.text('Jadwal Pengecualian'), findsOneWidget);
    expect(find.text('Semua Jadwal'), findsOneWidget);
    expect(find.byType(MonthView<Object?>), findsOneWidget);

    await tester.tap(find.text('Minggu').last);
    await tester.pumpAndSettle();
    expect(find.byType(WeekView<Object?>), findsOneWidget);

    await tester.tap(find.text('Hari').last);
    await tester.pumpAndSettle();
    expect(find.byType(DayView<Object?>), findsOneWidget);
  });
}

class _FakeSchoolBellRepository extends SchoolBellRepository {
  _FakeSchoolBellRepository() : super(dio: Dio());

  @override
  Future<List<SchoolBell>> getAll() async => const [];
}
