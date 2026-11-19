import 'package:material_ui/material_ui.dart';
import 'package:teras_admin/app/app_router.dart';

class TerasAdminApp extends StatelessWidget {
  const TerasAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Teras Admin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
    );
  }
}
