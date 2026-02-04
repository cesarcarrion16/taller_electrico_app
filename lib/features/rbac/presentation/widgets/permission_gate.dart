import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/auth_session_controller.dart';

class PermissionGate extends ConsumerWidget {
  final String? requiredPermission;
  final Widget child;

  const PermissionGate({
    super.key,
    required this.child,
    this.requiredPermission,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final allowed = requiredPermission == null ? true : session.can(requiredPermission!);

    if (allowed) return child;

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
          if (requiredPermission != null) ...[
            const SizedBox(height: 8),
            Text(
              'Permiso requerido: $requiredPermission',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
