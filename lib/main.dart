import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:teras_admin/app/teras_admin_app.dart';

void main() {
  usePathUrlStrategy();
  runApp(const TerasAdminApp());
}
