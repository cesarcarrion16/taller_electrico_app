import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/auth_session_controller.dart';
import '../../features/clientes/presentation/clientes_controller.dart';
import '../widgets/app_drawer.dart';
import '../widgets/route_transition_loader.dart';
import '../providers.dart';

/// Scaffold base para todas las pantallas autenticadas.
/// Evita repetir Drawer/AppBar en cada módulo.
class AppShell extends ConsumerStatefulWidget {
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
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  String? _lastLocation;
  bool _transitionLoading = false;

  void _triggerTransitionLoading() {
    setState(() => _transitionLoading = true);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      setState(() => _transitionLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final session = ref.watch(authSessionProvider);
    if (_lastLocation != null && _lastLocation != location && !_transitionLoading) {
      // Muestra un loader breve entre pantallas.
      _triggerTransitionLoading();
    }
    _lastLocation = location;
    final title = widget._titleForLocation(location);
    final isClientes = location == '/clientes' || location.startsWith('/clientes/');
    final canCreateCliente = session.can('crear_clientes');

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
          if (isClientes) ...[
            IconButton(
              tooltip: 'Actualizar clientes',
              icon: const Icon(Icons.refresh),
              onPressed: () => ref
                  .read(clientesControllerProvider.notifier)
                  .refresh(),
            ),
            if (canCreateCliente)
              IconButton(
                tooltip: 'Agregar cliente',
                icon: const Icon(Icons.person_add_alt_1),
                onPressed: () => context.push('/clientes/nuevo'),
              ),
          ],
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
      body: Stack(
        children: [
          // ⚠️ IMPORTANTE:
          // En un ShellRoute, `child` puede ser un Navigator interno de go_router.
          // Si lo envolvemos en AnimatedSwitcher/KeyedSubtree, durante la animación
          // quedan 2 Navigators con el MISMO GlobalKey en el árbol, causando:
          // "Duplicate GlobalKey detected in widget tree".
          // Por eso aquí NO animamos el switch del child; solo ponemos overlay loader.
          widget.child,
          if (_transitionLoading)
            const Positioned.fill(child: RouteTransitionLoader()),
        ],
      ),
    );
  }
}

