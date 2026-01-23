import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/auth_session_controller.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);

    Widget item({
      required IconData icon,
      required String title,
      required String route,
      String? permission,
    }) {
      final can = permission == null || session.can(permission);

      return ListTile(
        leading: Icon(icon, color: const Color(0xFFDBDBD7)),
        title: Text(
          title,
          style: const TextStyle(color: const Color(0xFFDBDBD7)),
        ),
        enabled: can,
        onTap: can
            ? () {
                Navigator.of(context).pop();
                context.go(route);
              }
            : null,
      );
    }

    return Drawer(
      backgroundColor: const Color(0xFF3E3E3A),
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF3A3A3A),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Taller Electromecánico',
                    style: TextStyle(
                      color: const Color(0xFFDBDBD7),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session.roles.isEmpty
                        ? 'Sin rol'
                        : session.roles.join(', '),
                    style: const TextStyle(color: const Color(0xFFDBDBD7)),
                  ),
                  if (session.nombreCompleto != null ||
                      session.email != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      session.nombreCompleto ?? session.email ?? '',
                      style: const TextStyle(color: const Color(0xFFDBDBD7)),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  item(
                    icon: Icons.dashboard,
                    title: 'Inicio',
                    route: '/dashboard',
                  ),
                  item(
                    icon: Icons.event,
                    title: 'Citas',
                    route: '/citas',
                    permission: 'ver_citas',
                  ),
                  item(
                    icon: Icons.person,
                    title: 'Clientes',
                    route: '/clientes',
                    permission: 'ver_clientes',
                  ),
                  item(
                    icon: Icons.directions_car,
                    title: 'Vehículos',
                    route: '/vehiculos',
                    permission: 'ver_vehiculos',
                  ),
                  item(
                    icon: Icons.request_quote,
                    title: 'Cotizaciones',
                    route: '/cotizaciones',
                    permission: 'ver_cotizaciones',
                  ),
                  item(
                    icon: Icons.build,
                    title: 'Órdenes de Trabajo',
                    route: '/ordenes',
                    permission: 'ver_ordenes_trabajo',
                  ),
                  item(
                    icon: Icons.inventory_2,
                    title: 'Inventario',
                    route: '/inventario',
                    permission: 'ver_repuestos',
                  ),
                  item(
                    icon: Icons.receipt_long,
                    title: 'Facturas',
                    route: '/facturas',
                    permission: 'ver_facturas',
                  ),
                  item(
                    icon: Icons.payments,
                    title: 'Pagos',
                    route: '/pagos',
                    permission: 'ver_pagos',
                  ),
                  item(
                    icon: Icons.bar_chart,
                    title: 'Reportes',
                    route: '/reportes',
                    permission: 'ver_reportes',
                  ),
                  const Divider(color: Colors.white24),
                  item(
                    icon: Icons.supervisor_account,
                    title: 'Usuarios',
                    route: '/usuarios',
                    permission: 'ver_usuarios',
                  ),
                  item(
                    icon: Icons.admin_panel_settings,
                    title: 'Roles',
                    route: '/roles',
                    permission: 'ver_roles',
                  ),
                  item(
                    icon: Icons.verified_user,
                    title: 'Permisos',
                    route: '/permisos',
                    permission: 'ver_permisos',
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3E3E3A),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await ref.read(authControllerProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
