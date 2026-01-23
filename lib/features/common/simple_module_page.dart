import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/presentation/auth_controller.dart';
import '../auth/presentation/auth_session_controller.dart';
import '../../core/widgets/app_drawer.dart';

/// Página placeholder reutilizable para módulos.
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

    final allowed =
        requiredPermission == null ||
        session.isAdmin ||
        session.permissions.contains(requiredPermission);

    if (!allowed) {
      return Scaffold(
        backgroundColor: const Color(0xFF3E3E3A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF135D66),
          foregroundColor: Colors.white,
          title: Text(title),
        ),
        drawer: const AppDrawer(),
        body: Center(
          child: Card(
            color: const Color(0xFF135D66),
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            margin: const EdgeInsets.all(20),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock, size: 48, color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    'Sin permiso para acceder',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Solicitá acceso a un administrador.',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF003C43),
      appBar: AppBar(
        backgroundColor: const Color(0xFF135D66),
        foregroundColor: Colors.white,
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Center(
        child: Card(
          color: const Color(0xFF135D66),
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          margin: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.construction, size: 48, color: Colors.white),
                const SizedBox(height: 10),
                Text(
                  'Módulo en construcción',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  session.nombreCompleto ?? session.email ?? '',
                  style: const TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
