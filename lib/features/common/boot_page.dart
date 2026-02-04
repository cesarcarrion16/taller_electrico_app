import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taller_electromecanico_app/core/session/session_providers.dart';

import '../../core/providers.dart';
import '../auth/presentation/auth_controller.dart';
// Make sure sessionManagerProvider is exported from this file.

/// Pantalla de arranque (Splash) para:
/// - Mostrar el logo mientras se recupera el token.
/// - Validar sesión (bootstrap /profile).
/// - Navegar a login o inicio sin parpadeos.
class BootPage extends ConsumerStatefulWidget {
  const BootPage({super.key});

  @override
  ConsumerState<BootPage> createState() => _BootPageState();
}

class _BootPageState extends ConsumerState<BootPage> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _init();
  }

  Future<void> _init() async {
    final storage = ref.read(storageProvider);
    final sessionManager = ref.read(sessionManagerProvider);
    final token = await storage.readToken();

    if (token != null && token.isNotEmpty) {
      // Cargar perfil/roles y marcar actividad.
      await ref.read(authControllerProvider.notifier).bootstrap();
      if (mounted) context.go('/inicio');
      return;
    }

    // Sin token => login
    sessionManager.clear();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: theme.colorScheme.surface,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('images/LogoSA.png', width: 170),
              const SizedBox(height: 18),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
