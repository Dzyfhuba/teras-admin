import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';

class SessionLoadingPage extends StatelessWidget {
  const SessionLoadingPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ListenableBuilder(
        listenable: session,
        builder: (_, child) {
          if (session.state != SessionState.retry) {
            return const CircularProgressIndicator();
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(session.message ?? 'Sesi belum dapat diperiksa.'),
              TextButton(
                onPressed: session.restore,
                child: const Text('Coba lagi'),
              ),
            ],
          );
        },
      ),
    ),
  );
}
