import 'package:material_ui/material_ui.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:teras_admin/app/teras_admin_app.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:teras_admin/features/auth/presentation/controllers/auth_controller.dart';

import 'features/shared/data/networking/api_client.dart';
import 'features/auth/data/storage/auth_token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await dotenv.load();
  session = AuthController(
    ApiClient(dotenv.get('API_BASE_URL')),
    AuthTokenStorage(),
  );
  session.restore();
  runApp(const TerasAdminApp());
}
