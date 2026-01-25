import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/auth_session_controller.dart';
import '../widgets/theme_pill_toggle.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Info de usuario (ajustá según tu modelo real)
    final userName = (session.nombreCompleto).toString();
    final userEmail = (session.email).toString();

    // Color del drawer (mantiene look estilo chaturbate: bar azul light / bar oscuro dark)
    final drawerBg = isDark ? const Color(0xFF24323D) : const Color(0xFF0C6A93);

    return Drawer(
      backgroundColor: drawerBg,
      child: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          userName.isNotEmpty ? userName : 'Usuario',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (userEmail.isNotEmpty)
                    Text(
                      userEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(height: 12),

                  // ✅ Toggle tipo pill Light/Dark (como tus screenshots)
                  const ThemePillToggle(),
                ],
              ),
            ),

            Divider(color: Colors.white.withOpacity(0.10), height: 1),

            // MENU
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Inicio',
                    onTap: () => _go(context, '/inicio'),
                  ),

                  _DrawerItem(
                    icon: Icons.event_rounded,
                    title: 'Citas',
                    enabled: session.can('ver_citas'),
                    onTap: () => _go(context, '/citas'),
                  ),

                  _DrawerItem(
                    icon: Icons.person_rounded,
                    title: 'Clientes',
                    enabled: session.can('ver_clientes'),
                    onTap: () => _go(context, '/clientes'),
                  ),

                  _DrawerItem(
                    icon: Icons.directions_car_rounded,
                    title: 'Vehículos',
                    enabled: session.can('ver_vehiculos'),
                    onTap: () => _go(context, '/vehiculos'),
                  ),

                  _DrawerItem(
                    icon: Icons.receipt_long_rounded,
                    title: 'Órdenes',
                    enabled: session.can('ver_ordenes'),
                    onTap: () => _go(context, '/ordenes'),
                  ),

                  _DrawerItem(
                    icon: Icons.inventory_2_rounded,
                    title: 'Inventario',
                    enabled: session.can('ver_inventario'),
                    onTap: () => _go(context, '/inventario'),
                  ),

                  _DrawerItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Reportes',
                    enabled: session.can('ver_reportes'),
                    onTap: () => _go(context, '/reportes'),
                  ),

                  const SizedBox(height: 8),
                  Divider(color: Colors.white.withOpacity(0.10), height: 1),
                  const SizedBox(height: 8),

                  _DrawerItem(
                    icon: Icons.manage_accounts_rounded,
                    title: 'Usuarios',
                    enabled: session.can('ver_usuarios'),
                    onTap: () => _go(context, '/usuarios'),
                  ),

                  _DrawerItem(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'Roles',
                    enabled: session.can('ver_roles'),
                    onTap: () => _go(context, '/roles'),
                  ),

                  _DrawerItem(
                    icon: Icons.lock_rounded,
                    title: 'Permisos',
                    enabled: session.can('ver_permisos'),
                    onTap: () => _go(context, '/permisos'),
                  ),
                ],
              ),
            ),

            // LOGOUT
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: Colors.white.withOpacity(0.30)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    // Cierra drawer primero
                    Navigator.of(context).pop();

                    // Logout backend/token
                    await ref.read(authControllerProvider.notifier).logout();

                    // Limpia sesión local
                    ref.read(authSessionProvider.notifier).clear();

                    // Navega a login
                    if (context.mounted) context.go('/login');
                  },
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text(
                    'Cerrar sesión',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String path) {
    Navigator.of(context).pop(); // cierra el drawer
    context.go(path);
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool enabled;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = Colors.white;
    final disabled = !enabled;

    return Opacity(
      opacity: disabled ? 0.45 : 1,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(
          title,
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: color.withOpacity(0.75),
        ),
        onTap: disabled ? null : onTap,
      ),
    );
  }
}
