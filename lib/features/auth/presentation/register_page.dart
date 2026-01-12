import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'auth_provider.dart';

class RegisterPage extends StatefulWidget {
  static const route = '/register';
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  // ✅ regex simple y suficientemente buena para front
  bool _isValidEmail(String email) {
    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return re.hasMatch(email);
  }

  void _showNiceSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: const Color(0xFF1E88E5),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0B1B3A),
              Color(0xFF0A1630),
              Color(0xFF060D1E),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Header
                  const Text(
                    'NUTRI-AI',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your smart nutrition account',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Card
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 420),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.25),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // ✅ Email con validación real
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (_) => context.read<AuthProvider>().clearError(),
                            decoration: InputDecoration(
                              labelText: 'Email',
                              prefixIcon: const Icon(Icons.mail_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) {
                              final email = (v ?? '').trim();
                              if (email.isEmpty) return 'El correo es obligatorio';
                              if (!_isValidEmail(email)) return 'Ingresa un correo válido (ej: usuario@dominio.com)';
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          // ✅ Password con validación mínima
                          TextFormField(
                            controller: _pass,
                            obscureText: true,
                            onChanged: (_) => context.read<AuthProvider>().clearError(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              helperText: 'Mínimo 6 caracteres',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) {
                              final pass = v ?? '';
                              if (pass.isEmpty) return 'La contraseña es obligatoria';
                              if (pass.length < 6) return 'La contraseña debe tener al menos 6 caracteres';
                              return null;
                            },
                          ),

                          const SizedBox(height: 14),

                          // ✅ Nuevo: repetir contraseña + validar igualdad
                          TextFormField(
                            controller: _pass2,
                            obscureText: true,
                            onChanged: (_) => context.read<AuthProvider>().clearError(),
                            decoration: InputDecoration(
                              labelText: 'Repetir contraseña',
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (v) {
                              final pass2 = v ?? '';
                              if (pass2.isEmpty) return 'Repite la contraseña';
                              if (pass2 != _pass.text) return 'Las contraseñas no coinciden';
                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: auth.loading
                                  ? null
                                  : () async {
                                      context.read<AuthProvider>().clearError();

                                      // ✅ valida todo el formulario
                                      final ok = _formKey.currentState?.validate() ?? false;
                                      if (!ok) return;

                                      final email = _email.text.trim();
                                      final pass = _pass.text;

                                      await auth.register(email, pass);

                                      if (!context.mounted) return;

                                      if (auth.error != null) {
                                        // opcional: si falla registro, limpia passwords
                                        _pass.clear();
                                        _pass2.clear();

                                        _showNiceSnack(context, auth.error!);
                                        return;
                                      }

                                      Navigator.pushReplacementNamed(context, '/profile-wizard');
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E88E5),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: auth.loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Crear cuenta',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          TextButton(
                            onPressed: auth.loading
                                ? null
                                : () {
                                    context.read<AuthProvider>().clearError();
                                    Navigator.pop(context);
                                  },
                            child: const Text('¿Ya tienes cuenta? Inicia sesión'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Powered by AI',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
