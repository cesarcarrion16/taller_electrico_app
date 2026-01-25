import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../core/layouts/app_shell.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/common/simple_module_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final storage = ref.watch(storageProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final token = await storage.readToken();
      final loggedIn = token != null && token.isNotEmpty;

      final goingLogin = state.matchedLocation == '/login';

      // Si hay token, cargamos /profile una sola vez (roles/permisos)
      if (loggedIn) {
        // bootstrap() es idempotente (tiene guard interno)
        // y centraliza el “arranque” de sesión sin depender del inicio.
        Future(() => ref.read(authControllerProvider.notifier).bootstrap());
      }

      if (!loggedIn && !goingLogin) return '/login';
      if (loggedIn && goingLogin) return '/inicio';
      return null;
    },
    routes: [
      // Pública
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),

      // Privadas bajo un Shell (AppBar + Drawer)
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/inicio',
            builder: (context, state) => const dashboardPage(),
          ),

          // MÓDULOS (placeholders por ahora)
          GoRoute(
            path: '/citas',
            builder: (context, state) => const SimpleModulePage(
              title: 'Citas',
              requiredPermission: 'ver_citas',
            ),
          ),
          GoRoute(
            path: '/clientes',
            builder: (context, state) => const SimpleModulePage(
              title: 'Clientes',
              requiredPermission: 'ver_clientes',
            ),
          ),
          GoRoute(
            path: '/vehiculos',
            builder: (context, state) => const SimpleModulePage(
              title: 'Vehículos',
              requiredPermission: 'ver_vehiculos',
            ),
          ),
          GoRoute(
            path: '/cotizaciones',
            builder: (context, state) => const SimpleModulePage(
              title: 'Cotizaciones',
              requiredPermission: 'ver_cotizaciones',
            ),
          ),
          GoRoute(
            path: '/ordenes',
            builder: (context, state) => const SimpleModulePage(
              title: 'Órdenes de Trabajo',
              requiredPermission: 'ver_ordenes_trabajo',
            ),
          ),
          GoRoute(
            path: '/inventario',
            builder: (context, state) => const SimpleModulePage(
              title: 'Inventario',
              requiredPermission: 'ver_repuestos',
            ),
          ),
          GoRoute(
            path: '/facturas',
            builder: (context, state) => const SimpleModulePage(
              title: 'Facturas',
              requiredPermission: 'ver_facturas',
            ),
          ),
          GoRoute(
            path: '/pagos',
            builder: (context, state) => const SimpleModulePage(
              title: 'Pagos',
              requiredPermission: 'ver_pagos',
            ),
          ),
          GoRoute(
            path: '/reportes',
            builder: (context, state) => const SimpleModulePage(
              title: 'Reportes',
              requiredPermission: 'ver_reportes',
            ),
          ),
          GoRoute(
            path: '/usuarios',
            builder: (context, state) => const SimpleModulePage(
              title: 'Usuarios',
              requiredPermission: 'ver_usuarios',
            ),
          ),
          GoRoute(
            path: '/roles',
            builder: (context, state) => const SimpleModulePage(
              title: 'Roles',
              requiredPermission: 'ver_roles',
            ),
          ),
          GoRoute(
            path: '/permisos',
            builder: (context, state) => const SimpleModulePage(
              title: 'Permisos',
              requiredPermission: 'ver_permisos',
            ),
          ),
        ],
      ),
    ],
  );
});
