import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:teras_admin/app/teras_admin_app.dart';

void main() {
  testWidgets('navigates and toggles responsive sidebar', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TerasAdminApp());
    await tester.pumpAndSettle();

    expect(find.text('Data Siswa'), findsNWidgets(2));

    await tester.tap(find.text('Data Guru').first);
    await tester.pumpAndSettle();
    expect(find.text('Data Guru'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Tutup sidebar'));
    await tester.pumpAndSettle();
    expect(find.text('Data Guru'), findsOneWidget);

    await tester.tap(find.byTooltip('Buka sidebar'));
    await tester.pumpAndSettle();
    expect(find.text('Data Guru'), findsNWidgets(2));

    tester.view.physicalSize = const Size(600, 800);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buka navigasi'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan Harian'), findsOneWidget);

    await tester.tap(find.text('Catatan Harian'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan Harian'), findsOneWidget);
  });

  testWidgets('opens student import form and validates missing file', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const TerasAdminApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Data Siswa').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import'));
    await tester.pumpAndSettle();

    expect(find.text('Import Data Siswa'), findsOneWidget);
    expect(find.text('Hasil import'), findsOneWidget);
    expect(
      find.text('Error validasi dari server akan ditampilkan di sini.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih file .xlsx terlebih dahulu.'), findsOneWidget);
  });
}
