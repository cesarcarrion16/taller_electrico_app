import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/presentation/auth_session_controller.dart';

class SimpleModulePage extends ConsumerWidget {
  final String title;
  final String? requiredPermission;

  const SimpleModulePage({
    super.key,
    required this.title,
    this.requiredPermission,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);

    final hasPermission = requiredPermission == null
        ? true
        : session.can(requiredPermission!);

    // Nota: estas rutas ya viven dentro de AppShell (que provee AppBar + Drawer).
    // Evitamos un Scaffold/AppBar adicional para que NO se duplique el título.
    return hasPermission ? _ModuleContent(title: title) : _NoPermissionView();
  }
}

class _ModuleContent extends StatelessWidget {
  final String title;

  const _ModuleContent({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Módulo $title',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

class _NoPermissionView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_outline, size: 48),
          const SizedBox(height: 12),
          Text(
            'No tenés permisos para acceder a este módulo',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
