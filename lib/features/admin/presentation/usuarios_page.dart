import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_session_controller.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/utils/navigation.dart';
import 'admin_providers.dart';
import '../domain/admin_models.dart';

class UsuariosPage extends ConsumerStatefulWidget {
  const UsuariosPage({super.key});

  @override
  ConsumerState<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends ConsumerState<UsuariosPage> {
  final _q = TextEditingController();

  Future<void> _deleteUser(AdminUser u) async {
    final session = ref.read(authSessionProvider);
    if (!session.can('eliminar_usuarios')) {
      await AppDialogs.alert(
        context,
        title: 'Sin permiso',
        message: 'No tenés permiso para eliminar usuarios.',
      );
      return;
    }
    final ok = await AppDialogs.confirm(
      context,
      title: 'Eliminar usuario',
      message:
          '¿Eliminar a "${u.nombre ?? u.usuario ?? ('Usuario #${u.id}')}"?\nEsta acción no se puede deshacer.',
      okText: 'Eliminar',
    );
    if (!ok) return;
    try {
      final repo = ref.read(adminRepositoryProvider);
      await repo.deleteUsuario(u.id);
      await ref.read(usuariosControllerProvider.notifier).refresh();
      if (mounted) {
        await AppDialogs.alert(
          context,
          title: 'Listo',
          message: 'Usuario eliminado.',
        );
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.alert(
          context,
          title: 'Error',
          message: 'No se pudo eliminar.\n${e.toString()}',
        );
      }
    }
  }

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (!session.can('ver_usuarios')) {
      return const Center(child: Text('Sin permiso para ver usuarios'));
    }

    final asyncUsers = ref.watch(usuariosControllerProvider);
    final canCreate = session.can('crear_usuarios');
    final canEdit = session.can('editar_usuarios');
    final canDelete = session.can('eliminar_usuarios');
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 800;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _q,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Buscar por nombre, usuario o email',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Refrescar',
                onPressed: () =>
                    ref.read(usuariosControllerProvider.notifier).refresh(),
                icon: const Icon(Icons.refresh),
              ),
              if (canCreate) ...[
                const SizedBox(width: 4),
                FilledButton.icon(
                  onPressed: () => goModule(context, '/usuarios/nuevo'),
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text(
                    'Nuevo',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: asyncUsers.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorBox(
                message:
                    'No se pudieron cargar los usuarios. Verificá que el backend tenga /api/usuarios y permisos.',
                details: e.toString(),
              ),
              data: (users) {
                final q = _q.text.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? users
                    : users.where((u) {
                        final s =
                            '${u.nombre ?? ''} ${u.usuario ?? ''} ${u.email ?? ''}'
                                .toLowerCase();
                        return s.contains(q);
                      }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No hay usuarios'));
                }

                if (isNarrow) {
                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final u = filtered[i];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.person_outline),
                          title: Text(u.nombre ?? 'Usuario #${u.id}'),
                          subtitle: Text(
                            '${u.usuario ?? '-'} • ${u.email ?? '-'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: (canEdit || canDelete)
                              ? PopupMenuButton<String>(
                                  onSelected: (v) async {
                                    if (v == 'edit') {
                                      context.go('/usuarios/editar/${u.id}');
                                    } else if (v == 'delete') {
                                      await _deleteUser(u);
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    if (canEdit)
                                      const PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Editar'),
                                      ),
                                    if (canDelete)
                                      const PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Eliminar'),
                                      ),
                                  ],
                                )
                              : null,
                        ),
                      );
                    },
                  );
                }

                return SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Nombre')),
                      DataColumn(label: Text('Usuario')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Activo')),
                      DataColumn(label: Text('Acciones')),
                    ],
                    rows: filtered
                        .map(
                          (u) => DataRow(
                            cells: [
                              DataCell(Text(u.id.toString())),
                              DataCell(Text(u.nombre ?? '-')),
                              DataCell(Text(u.usuario ?? '-')),
                              DataCell(Text(u.email ?? '-')),
                              DataCell(
                                Text(
                                  u.activo == null
                                      ? '-'
                                      : (u.activo! ? 'Sí' : 'No'),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    if (canEdit)
                                      IconButton(
                                        tooltip: 'Editar',
                                        onPressed: () => context.go(
                                          '/usuarios/editar/${u.id}',
                                        ),
                                        icon: const Icon(Icons.edit),
                                      ),
                                    if (canDelete)
                                      IconButton(
                                        tooltip: 'Eliminar',
                                        onPressed: () => _deleteUser(u),
                                        icon: const Icon(Icons.delete),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.details});
  final String message;
  final String details;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(details, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
