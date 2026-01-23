import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/presentation/auth_controller.dart';
import '../auth/presentation/auth_session_controller.dart';
import '../../core/widgets/app_drawer.dart';

/// Paleta gris estándar (consistente en login/dashboard/menu)
const Color _kBg = Color(0xFF3E3E3A);
const Color _kSurface = Color(0xFF8E8E8E);
const Color _kSurfaceAlt = Color(0xFF242424);
const Color _kBorder = Color(0xFFDBDBD7);
const Color _kAccent = Color(0xFFDBDBD7);

class DashboardItem {
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final String? requiredPermission;

  const DashboardItem({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    this.requiredPermission,
  });
}

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  List<DashboardItem> _items() => const [
    DashboardItem(
      title: 'Citas',
      subtitle: 'Agenda y programación',
      route: '/citas',
      icon: Icons.event,
      requiredPermission: 'ver_citas',
    ),
    DashboardItem(
      title: 'Clientes',
      subtitle: 'Gestión de clientes',
      route: '/clientes',
      icon: Icons.person,
      requiredPermission: 'ver_clientes',
    ),
    DashboardItem(
      title: 'Vehículos',
      subtitle: 'Información e historial',
      route: '/vehiculos',
      icon: Icons.directions_car,
      requiredPermission: 'ver_vehiculos',
    ),
    DashboardItem(
      title: 'Cotizaciones',
      subtitle: 'Proformas y aprobación',
      route: '/cotizaciones',
      icon: Icons.request_quote,
      requiredPermission: 'ver_cotizaciones',
    ),
    DashboardItem(
      title: 'Órdenes de Trabajo',
      subtitle: 'OTs y estados',
      route: '/ordenes',
      icon: Icons.build,
      requiredPermission: 'ver_ordenes_trabajo',
    ),
    DashboardItem(
      title: 'Inventario',
      subtitle: 'Repuestos y alertas',
      route: '/inventario',
      icon: Icons.inventory_2,
      requiredPermission: 'ver_repuestos',
    ),
    DashboardItem(
      title: 'Facturas',
      subtitle: 'Facturación del taller',
      route: '/facturas',
      icon: Icons.receipt_long,
      requiredPermission: 'ver_facturas',
    ),
    DashboardItem(
      title: 'Pagos',
      subtitle: 'Pagos y abonos',
      route: '/pagos',
      icon: Icons.payments,
      requiredPermission: 'ver_pagos',
    ),
    DashboardItem(
      title: 'Reportes',
      subtitle: 'Indicadores y exportaciones',
      route: '/reportes',
      icon: Icons.bar_chart,
      requiredPermission: 'ver_reportes',
    ),
    DashboardItem(
      title: 'Administración',
      subtitle: 'Usuarios / Roles / Permisos',
      route: '/usuarios',
      icon: Icons.admin_panel_settings,
      requiredPermission: 'ver_usuarios',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);

    // Si hay token pero aún no hay roles/permisos (app recién abierta),
    // intenta completar la sesión con /profile (bootstrap).
    if (session.roles.isEmpty && session.permissions.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(authControllerProvider.notifier).bootstrap();
      });
    }

    final items = _items();

    final name = (session.nombreCompleto ?? '').trim().isNotEmpty
        ? session.nombreCompleto!.trim()
        : (session.email ?? 'Bienvenido');

    // Rol "visible" (normaliza casos donde venga "Cliente" pero realmente sea Admin por permisos)
    final rawRole = session.roles.isEmpty ? '' : session.roles.join(', ');
    final hasAdminPerm = session.permissions.any((p) {
      final x = p.toLowerCase();
      return x.contains('ver_usuarios') ||
          x.contains('ver_roles') ||
          x.contains('ver_permisos') ||
          x.contains('admin') ||
          x.contains('administrar');
    });

    final visibleRole = (rawRole.trim().isEmpty)
        ? (hasAdminPerm ? 'Administrador' : 'Sin rol')
        : ((rawRole.toLowerCase().contains('cliente') && hasAdminPerm)
              ? 'Administrador'
              : rawRole);

    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: _kBg,
      appBar: AppBar(
        title: const Text(
          'Menú Principal',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800),
        ),
        backgroundColor: _kSurface,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(name: name, role: visibleRole),
              const SizedBox(height: 14),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final width = c.maxWidth;

                    final crossAxisCount = width >= 1100
                        ? 4
                        : width >= 850
                        ? 3
                        : width >= 520
                        ? 2
                        : 1;

                    final aspect = width >= 1100
                        ? 1.55
                        : width >= 850
                        ? 1.45
                        : width >= 520
                        ? 1.35
                        : 1.25;

                    return GridView.builder(
                      itemCount: items.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: aspect,
                      ),
                      itemBuilder: (context, i) {
                        final it = items[i];
                        final can = it.requiredPermission == null
                            ? true
                            : session.can(it.requiredPermission!);

                        return _DashboardCard(
                          item: it,
                          enabled: can,
                          onTap: can ? () => context.go(it.route) : null,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final String role;

  const _Header({required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final isAdmin = role.toLowerCase().contains('admin');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _kSurfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _kBorder),
            ),
            child: const Icon(Icons.person, color: _kAccent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Rol: $role',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isAdmin ? const Color(0xFF2A2A2A) : _kSurfaceAlt,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _kBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isAdmin
                                ? Icons.admin_panel_settings
                                : Icons.badge_outlined,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isAdmin ? 'Administrador' : 'Usuario',
                            style: const TextStyle(
                              color: _kBorder,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
            decoration: BoxDecoration(
              color: _kSurfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _kBorder),
            ),
            child: Row(
              children: const [
                Icon(Icons.build, size: 18, color: _kBorder),
                SizedBox(width: 6),
                Text(
                  'Taller',
                  style: TextStyle(
                    color: _kBorder,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final DashboardItem item;
  final bool enabled;
  final VoidCallback? onTap;

  const _DashboardCard({
    required this.item,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap:
          onTap ??
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No tienes permiso para acceder a este módulo'),
              ),
            );
          },
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _kSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _kBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: _kSurfaceAlt,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _kBorder),
                    ),
                    child: Icon(item.icon, color: _kAccent),
                  ),
                  const Spacer(),
                  if (!enabled)
                    const Icon(Icons.lock_outline, color: Colors.black54),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black87),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Text(
                    'Abrir',
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.chevron_right, color: Colors.black87),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
