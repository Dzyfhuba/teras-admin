import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:teras_admin/app/teras_admin_app.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  usePathUrlStrategy();
  await dotenv.load();
  runApp(const TerasAdminApp());
}
