import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final form = GlobalKey<FormState>();
  bool busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await session.login(email.text.trim(), password.text);
    } on DioException catch (e) {
      final data = e.response?.data;
      error = data is Map && data['errors'] is Map
          ? (data['errors'] as Map).values.expand((v) => v as List).join('\n')
          : data is Map && data['message'] is String
          ? data['message']
          : 'Server belum dapat dihubungi.';
    } catch (_) {
      error = 'Sesi belum dapat disimpan. Coba lagi.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Masuk ke Teras Admin',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Masukkan alamat email.'
                        : null,
                  ),
                  TextFormField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Masukkan password.' : null,
                    onFieldSubmitted: (_) => submit(),
                  ),
                  if (error != null || session.message != null)
                    Text(error ?? session.message!),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy ? null : submit,
                    child: Text(busy ? 'Memeriksa...' : 'Masuk'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
