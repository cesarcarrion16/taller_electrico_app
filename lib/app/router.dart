import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../core/layouts/app_shell.dart';
import '../core/navigation/root_navigator_key.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/auth_session_controller.dart';
import '../features/dashboard/dashboard_page.dart';
import '../features/common/simple_module_page.dart';
import '../features/common/no_permission_page.dart';

// Clientes
import '../features/clientes/presentation/clientes_page.dart';
import '../features/clientes/presentation/cliente_form_page.dart';
import '../features/clientes/domain/cliente.dart';

// RBAC (Usuarios / Roles / Permisos)
import '../features/rbac/presentation/roles/roles_page.dart';
import '../features/rbac/presentation/permissions/permissions_page.dart';
import '../features/rbac/presentation/users/users_page.dart';
import '../features/rbac/presentation/roles/role_permissions_page.dart';
import '../features/rbac/presentation/roles/role_users_page.dart';
import '../features/rbac/presentation/users/user_roles_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final storage = ref.watch(storageProvider);

  final permRoutes = <String, String>{
    '/usuarios': 'ver_usuarios',
    '/roles': 'ver_roles',
    '/permisos': 'ver_permisos',
    '/clientes': 'ver_clientes',
  };

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) async {
      final token = await storage.readToken();
      final loggedIn = token != null && token.isNotEmpty;

      final goingLogin = state.matchedLocation == '/login';
      final session = ref.read(authSessionProvider);


      // Si hay token, cargamos /profile una sola vez (roles/permisos)
      if (loggedIn) {
        // bootstrap() es idempotente (tiene guard interno)
        // y centraliza el “arranque” de sesión sin depender del inicio.
        Future(() => ref.read(authControllerProvider.notifier).bootstrap());
      }


// ✅ Control de permisos por ruta (no solo por botones).
if (loggedIn) {
  for (final entry in permRoutes.entries) {
    final path = entry.key;
    final perm = entry.value;
    if (state.matchedLocation == path || state.matchedLocation.startsWith('$path/')) {
      if (!session.can(perm)) return '/sin-permiso?from=${Uri.encodeComponent(state.matchedLocation)}';
    }
  }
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

          GoRoute(
            path: '/sin-permiso',
            builder: (context, state) => NoPermissionPage(from: state.uri.queryParameters['from']),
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
            builder: (context, state) => const ClientesPage(),
            routes: [
              GoRoute(
                path: 'nuevo',
                builder: (context, state) => const ClienteFormPage(),
              ),
              GoRoute(
                path: 'editar',
                builder: (context, state) {
                  final c = state.extra;
                  return ClienteFormPage(initial: c as Cliente);
                },
              ),
            ],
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
            builder: (context, state) => const UsersPage(),
          ),
          GoRoute(
            path: '/roles',
            builder: (context, state) => const RolesPage(),
          ),
          GoRoute(
            path: '/permisos',
            builder: (context, state) => const PermissionsPage(),
          ),

          // Subrutas RBAC (para navegación directa / deep links)
          GoRoute(
            path: '/roles/:id/permisos',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              return RolePermissionsPage(roleId: id);
            },
          ),
          GoRoute(
            path: '/roles/:id/usuarios',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              final name = (state.uri.queryParameters['name'] ?? 'Rol').toString();
              return RoleUsersPage(roleId: id, roleName: name);
            },
          ),
          GoRoute(
            path: '/usuarios/:id/roles',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '');
              return UserRolesPage(userId: id);
            },
          ),
        ],
      ),
    ],
  );
});
