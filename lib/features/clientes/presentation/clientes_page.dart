import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taller_electromecanico_app/core/widgets/shimmer.dart';

import '../../auth/presentation/auth_session_controller.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../domain/cliente.dart';
import 'clientes_controller.dart';

class ClientesPage extends ConsumerStatefulWidget {
  const ClientesPage({super.key});

  @override
  ConsumerState<ClientesPage> createState() => _ClientesPageState();
}

class _ClientesPageState extends ConsumerState<ClientesPage> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _q = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      setState(() => _q = v.trim().toLowerCase());
    });
  }

  List<Cliente> _filter(List<Cliente> all) {
    if (_q.isEmpty) return all;
    return all.where((c) {
      final hay = [
        c.nombreCompleto,
        c.cedula ?? '',
        c.telefono ?? '',
        c.email ?? '',
      ].join(' ').toLowerCase();
      return hay.contains(_q);
    }).toList();
  }

  Future<void> _openForm({Cliente? c}) async {
    final ok = c == null
        ? await context.push<bool>('/clientes/nuevo')
        : await context.push<bool>('/clientes/editar', extra: c);

    if (!mounted) return;
    if (ok == true) {
      await AppDialogs.alert(
        context,
        title: 'Éxito',
        message: c == null ? 'Cliente creado' : 'Cliente actualizado',
      );
    }
  }

  Future<void> _delete(Cliente c) async {
    final session = ref.read(authSessionProvider);
    if (!session.can('eliminar_clientes')) {
      await AppDialogs.alert(
        context,
        title: 'Sin permiso',
        message: 'No tienes permiso para eliminar clientes',
      );
      return;
    }

    final confirm = await AppDialogs.confirm(
      context,
      title: 'Eliminar cliente',
      message: '¿Eliminar a "${c.nombreCompleto}"?',
      cancelText: 'Cancelar',
      okText: 'Eliminar',
    );
    if (!confirm) return;

    final res = await ref
        .read(clientesControllerProvider.notifier)
        .delete(c.id);
    if (!mounted) return;

    if (res.success) {
      await AppDialogs.alert(
        context,
        title: 'Éxito',
        message: 'Cliente eliminado',
      );
    } else {
      // Si el backend devuelve errores por validación/relación (422), tratamos de mostrar algo útil.
      final firstError =
          (res.errors?.values
                  .whereType<List>()
                  .expand((e) => e)
                  .whereType<String>()
                  .cast<String?>()
                  .firstWhere(
                    (e) => e != null && e.trim().isNotEmpty,
                    orElse: () => null,
                  ))
              ?.toString();
      await AppDialogs.alert(
        context,
        title: 'No se pudo eliminar',
        message: firstError ?? res.message ?? 'No se pudo eliminar',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    final canView = session.can('ver_clientes');
    final canCreate = session.can('crear_clientes');
    final canEdit = session.can('editar_clientes');

    if (!canView) {
      return const Scaffold(
        body: Center(child: Text('No tienes permiso para ver clientes')),
      );
    }

    final asyncClientes = ref.watch(clientesControllerProvider);

    // NOTA: el AppBar lo maneja AppShell (título + acciones).
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar por nombre, cédula, teléfono o email',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: asyncClientes.when(
            loading: () => const ShimmerList(),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (all) {
              final items = _filter(all);
              if (items.isEmpty) {
                return const Center(child: Text('No hay clientes'));
              }
              return RefreshIndicator(
                onRefresh: () =>
                    ref.read(clientesControllerProvider.notifier).refresh(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final c = items[i];
                    return Card(
                      child: ListTile(
                        title: Text(c.nombreCompleto),
                        subtitle: Text(
                          [
                            if ((c.cedula ?? '').trim().isNotEmpty)
                              'Cédula: ${c.cedula}',
                            if ((c.telefono ?? '').trim().isNotEmpty)
                              'Tel: ${c.telefono}',
                            if ((c.email ?? '').trim().isNotEmpty) c.email,
                          ].join(' • '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Wrap(
                          spacing: 8,
                          children: [
                            if (canEdit)
                              IconButton(
                                onPressed: () => _openForm(c: c),
                                icon: const Icon(Icons.edit),
                                tooltip: 'Editar',
                              ),
                            if (session.can('eliminar_clientes'))
                              IconButton(
                                onPressed: () => _delete(c),
                                icon: const Icon(Icons.delete_outline),
                                tooltip: 'Eliminar',
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
