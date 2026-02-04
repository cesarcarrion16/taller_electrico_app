import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NoPermissionPage extends StatelessWidget {
  const NoPermissionPage({super.key, this.from});

  final String? from;

  @override
  Widget build(BuildContext context) {
    final msg = (from == null || from!.trim().isEmpty)
        ? 'No tienes permisos para acceder a este módulo.'
        : 'No tienes permisos para acceder a: $from';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sin permiso'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 72),
                const SizedBox(height: 16),
                Text(
                  msg,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'Si crees que es un error, pedí a un administrador que te asigne el permiso correspondiente.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => context.go('/inicio'),
                  icon: const Icon(Icons.home),
                  label: const Text('Volver al inicio'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
