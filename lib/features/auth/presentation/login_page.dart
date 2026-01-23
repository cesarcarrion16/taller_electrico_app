import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'auth_controller.dart';
import 'auth_session_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isButtonEnabled = false;
  String? _errorMessage;

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _email.addListener(_checkFields);
    _password.addListener(_checkFields);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _animationController.forward();
  }

  void _checkFields() {
    final enabled = _email.text.trim().isNotEmpty && _password.text.isNotEmpty;
    if (enabled != _isButtonEnabled) {
      setState(() => _isButtonEnabled = enabled);
    }
  }

  @override
  void dispose() {
    _email.removeListener(_checkFields);
    _password.removeListener(_checkFields);
    _email.dispose();
    _password.dispose();
    _animationController.dispose();
    super.dispose();
  }

  OutlineInputBorder _borderStyle() {
    return OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white70),
      borderRadius: BorderRadius.circular(15),
    );
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);

    final email = _email.text.trim();
    final pass = _password.text;

    if (email.isEmpty || !email.contains('@') || pass.isEmpty) {
      setState(() => _errorMessage = 'Por favor revisa correo y contraseña.');
      return;
    }

    final controller = ref.read(authControllerProvider.notifier);
    final result = await controller.login(email, pass);

    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _errorMessage =
            result.message ?? 'Error: correo o contraseña incorrectos';
      });
      return;
    }

    // Validación adicional (por si /profile no vino en login):
    final session = ref.read(authSessionProvider);
    if (session.roles.isEmpty && session.permissions.isEmpty) {
      // Intentamos bootstrap una sola vez
      await controller.bootstrap();
    }

    final validated = ref.read(authSessionProvider);
    if (validated.roles.isEmpty && validated.permissions.isEmpty) {
      setState(() {
        _errorMessage = 'No se pudo identificar el rol del usuario.';
      });
      return;
    }

    _email.clear();
    _password.clear();
    if (mounted) context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFDBDBD7),
      body: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Card(
                color: const Color(0xFF3E3E3A),
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('images/LogoSA.png', height: 120),
                      const SizedBox(height: 18),
                      const Text(
                        'Iniciar Sesión',
                        style: TextStyle(
                          color: const Color(0xFFDBDBD7),
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: _email,
                        label: 'Correo electrónico',
                        icon: Icons.email,
                      ),
                      const SizedBox(height: 15),
                      _buildPasswordField(),
                      const SizedBox(height: 20),
                      _buildLoginButton(loading: loading),
                      if (_errorMessage != null) _buildErrorBox(_errorMessage!),
                      const SizedBox(height: 10),
                      _buildForgotPasswordButton(),
                      _buildRegisterButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white),
        prefixIcon: Icon(icon, color: Colors.white),
        enabledBorder: _borderStyle(),
        focusedBorder: _borderStyle(),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _password,
      obscureText: !_isPasswordVisible,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Contraseña',
        labelStyle: const TextStyle(color: Colors.white),
        prefixIcon: const Icon(Icons.lock, color: Colors.white),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.white,
          ),
          onPressed: () =>
              setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
        enabledBorder: _borderStyle(),
        focusedBorder: _borderStyle(),
      ),
    );
  }

  Widget _buildLoginButton({required bool loading}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFDBDBD7),
          foregroundColor: const Color(0xFF242424),
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: (_isButtonEnabled && !loading) ? _submit : null,
        child: loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text(
                'Iniciar Sesión',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return TextButton(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registro: próximamente.')),
        );
      },
      child: const Text(
        '¿No tienes cuenta? ¡Regístrate!',
        style: TextStyle(color: const Color(0xFFB0B0B0)),
      ),
    );
  }

  Widget _buildForgotPasswordButton() {
    return TextButton(
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recuperación: próximamente.')),
        );
      },
      child: const Text(
        '¿Olvidaste tu contraseña?',
        style: TextStyle(color: const Color(0xFFB0B0B0)),
      ),
    );
  }

  Widget _buildErrorBox(String message) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFB0B0B0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.black),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
