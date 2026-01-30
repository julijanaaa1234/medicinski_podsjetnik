import 'package:flutter/material.dart';
import '../routing/app_routes.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isRegister = true;
  bool loading = false;

  final emailC = TextEditingController();
  final passC = TextEditingController();
  final nameC = TextEditingController();

  String? error;

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    nameC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      // TODO: spoji Firebase/AuthService ako ga koristiš.
      await Future<void>.delayed(const Duration(milliseconds: 300));

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isRegister ? 'Registracija' : 'Prijava')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              if (isRegister)
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(labelText: 'Ime / nadimak'),
                ),
              TextField(
                controller: emailC,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              TextField(
                controller: passC,
                decoration: const InputDecoration(labelText: 'Lozinka'),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              if (error != null)
                Text(
                  error!,
                  style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
                ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: loading ? null : _submit,
                  child: Text(loading ? '...' : (isRegister ? 'Registriraj se' : 'Prijavi se')),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => isRegister = !isRegister),
                child: Text(isRegister ? 'Već imaš račun? Prijava' : 'Nemaš račun? Registracija'),
              ),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.home),
                child: const Text('Nastavi bez računa'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
