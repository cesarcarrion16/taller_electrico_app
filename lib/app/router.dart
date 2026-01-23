import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/common/simple_module_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final storage = ref.watch(storageProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) async {
      final token = await storage.getToken();
      final loggedIn = token != null && token.isNotEmpty;

      final goingLogin = state.matchedLocation == '/login';

      if (!loggedIn && !goingLogin) return '/login';
      if (loggedIn && goingLogin) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardPage(),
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
  );
});
