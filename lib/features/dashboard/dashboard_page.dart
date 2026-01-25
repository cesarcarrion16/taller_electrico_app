import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/presentation/auth_session_controller.dart';

class dashboardItem {
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final String? requiredPermission;

  const dashboardItem({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    this.requiredPermission,
  });
}

class dashboardPage extends ConsumerWidget {
  const dashboardPage({super.key});

  List<dashboardItem> _items() => const [
    dashboardItem(
      title: 'Citas',
      subtitle: 'Agenda y programación',
      route: '/citas',
      icon: Icons.event,
      requiredPermission: 'ver_citas',
    ),
    dashboardItem(
      title: 'Clientes',
      subtitle: 'Registro, historial y contacto',
      route: '/clientes',
      icon: Icons.person,
      requiredPermission: 'ver_clientes',
    ),
    dashboardItem(
      title: 'Vehículos',
      subtitle: 'Placas, modelos y ficha técnica',
      route: '/vehiculos',
      icon: Icons.directions_car,
      requiredPermission: 'ver_vehiculos',
    ),
    dashboardItem(
      title: 'Cotizaciones',
      subtitle: 'Presupuestos y aprobación',
      route: '/cotizaciones',
      icon: Icons.request_quote,
      requiredPermission: 'ver_cotizaciones',
    ),
    dashboardItem(
      title: 'Órdenes de Trabajo',
      subtitle: 'Crear, asignar y dar seguimiento',
      route: '/ordenes',
      icon: Icons.build,
      requiredPermission: 'ver_ordenes_trabajo',
    ),
    dashboardItem(
      title: 'Inventario',
      subtitle: 'Repuestos y movimientos',
      route: '/inventario',
      icon: Icons.inventory_2,
      requiredPermission: 'ver_repuestos',
    ),
    dashboardItem(
      title: 'Facturas',
      subtitle: 'Facturación y estados',
      route: '/facturas',
      icon: Icons.receipt_long,
      requiredPermission: 'ver_facturas',
    ),
    dashboardItem(
      title: 'Pagos',
      subtitle: 'Cobros y registro de pagos',
      route: '/pagos',
      icon: Icons.payments,
      requiredPermission: 'ver_pagos',
    ),
    dashboardItem(
      title: 'Reportes',
      subtitle: 'Estadísticas y métricas',
      route: '/reportes',
      icon: Icons.bar_chart,
      requiredPermission: 'ver_reportes',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final items = _items();

    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 1200
            ? 4
            : width >= 900
            ? 3
            : 2;

        // Un poco más alto para evitar overflow en texto
        final childAspectRatio = width >= 900 ? 1.25 : 1.12;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: childAspectRatio,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              final can =
                  item.requiredPermission == null ||
                  session.can(item.requiredPermission!);

              return _dashboardTile(
                item: item,
                enabled: can,
                onTap: can ? () => context.go(item.route) : null,
                scheme: scheme,
              );
            },
          ),
        );
      },
    );
  }
}

class _dashboardTile extends StatelessWidget {
  const _dashboardTile({
    required this.item,
    required this.enabled,
    required this.onTap,
    required this.scheme,
  });

  final dashboardItem item;
  final bool enabled;
  final VoidCallback? onTap;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scheme.primary.withOpacity(0.25)),
                  ),
                  child: Icon(item.icon, color: scheme.primary),
                ),
                const SizedBox(height: 12),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface.withOpacity(0.70),
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      'Abrir',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
