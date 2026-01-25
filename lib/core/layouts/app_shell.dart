import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../widgets/app_drawer.dart';

/// Scaffold base para todas las pantallas autenticadas.
/// Evita repetir Drawer/AppBar en cada módulo.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  String _titleForLocation(String location) {
    final map = <String, String>{
      '/inicio': 'Inicio',
      '/citas': 'Citas',
      '/clientes': 'Clientes',
      '/vehiculos': 'Vehículos',
      '/cotizaciones': 'Cotizaciones',
      '/ordenes': 'Órdenes de Trabajo',
      '/inventario': 'Inventario',
      '/facturas': 'Facturas',
      '/pagos': 'Pagos',
      '/reportes': 'Reportes',
      '/usuarios': 'Usuarios',
      '/roles': 'Roles',
      '/permisos': 'Permisos',
    };

    for (final entry in map.entries) {
      if (location == entry.key || location.startsWith('${entry.key}/')) {
        return entry.value;
      }
    }
    return 'Taller';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final title = _titleForLocation(location);

    return Scaffold(
      appBar: AppBar(
        // Permite que el título se parta en 2 líneas cuando es largo
        // (por ejemplo: "Órdenes de Trabajo").
        toolbarHeight: 72,
        title: Text(
          title,
          maxLines: 2,
          softWrap: true,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: child,
    );
  }
}
