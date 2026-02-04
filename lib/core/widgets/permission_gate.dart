import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_providers.dart';

class PermissionGate extends ConsumerWidget {
  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback,
  });

  final String permission;
  final Widget child;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionManagerProvider);

    // Si aún está inicializando sesión, opcional: loader simple
    if (!session.ready) {
      return const Center(child: CircularProgressIndicator());
    }

    final allowed = session.permissions.contains(permission);

    if (allowed) return child;

    return fallback ??
        Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No tenés permiso para acceder.\nPermiso requerido: $permission',
              textAlign: TextAlign.center,
            ),
          ),
        );
  }
}
