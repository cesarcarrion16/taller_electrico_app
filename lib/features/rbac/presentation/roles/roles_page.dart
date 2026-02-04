import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/rbac_providers.dart';
import '../../domain/rbac_models.dart';
import '../widgets/permission_gate.dart';
import '../../../../core/widgets/shimmer.dart';

class RolesPage extends ConsumerStatefulWidget {
  const RolesPage({super.key});

  @override
  ConsumerState<RolesPage> createState() => _RolesPageState();
}

class _RolesPageState extends ConsumerState<RolesPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      requiredPermission: 'ver_roles',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Header(
              searchCtrl: _searchCtrl,
              onAdd: () => _openRoleDialog(context),
              onSearchChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ref
                  .watch(rolesProvider)
                  .when(
                    data: (roles) {
                      final q = _searchCtrl.text.trim().toLowerCase();
                      final filtered = q.isEmpty
                          ? roles
                          : roles
                                .where((r) => r.name.toLowerCase().contains(q))
                                .toList();

                      if (filtered.isEmpty) {
                        return const Center(
                          child: Text('No hay roles para mostrar'),
                        );
                      }

                      return ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final role = filtered[i];
                          return _RoleTile(
                            role: role,
                            onEdit: () => _openRoleDialog(context, role: role),
                            onDelete: () => _confirmDelete(context, role),
                            onPermissions: () async {
                                final updated = await context.push<bool>('/roles/${role.id}/permisos');
                                if (!mounted) return;
                                if (updated == true) {
                                  ref.invalidate(rolesProvider);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Permisos guardados correctamente')),
                                  );
                                }
                              },
                            onUsers: () async {
                              await context.push('/roles/${role.id}/usuarios?name=${Uri.encodeComponent(role.name)}');
                            },

                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => _ErrorView(
                      message: e.toString(),
                      onRetry: () => ref.invalidate(rolesProvider),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openRoleDialog(BuildContext context, {RoleModel? role}) async {
    final nameCtrl = TextEditingController(text: role?.name ?? '');
    final isEdit = role != null;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEdit ? 'Editar rol' : 'Crear rol'),
          content: TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nombre del rol',
              hintText: 'admin / mecanico / recepcion',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isEdit ? 'Guardar' : 'Crear'),
            ),
          ],
        );
      },
    );

    if (ok != true) return;

    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;

    final repo = ref.read(rbacRepositoryProvider);
    final result = isEdit
        ? await repo.updateRole(id: role.id, name: name)
        : await repo.createRole(name: name);

    if (!mounted) return;

    if (result.success) {
      ref.invalidate(rolesProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? (isEdit ? 'Rol actualizado' : 'Rol creado'),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'No se pudo guardar el rol')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, RoleModel role) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar rol'),
        content: Text('¿Seguro que querés eliminar el rol "${role.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final repo = ref.read(rbacRepositoryProvider);
    final res = await repo.deleteRole(role.id);
    if (!mounted) return;

    if (res.success) {
      ref.invalidate(rolesProvider);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res.message ?? 'Rol eliminado')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? 'No se pudo eliminar')),
      );
    }
  }
}

class _Header extends StatelessWidget {
  final TextEditingController searchCtrl;
  final VoidCallback onAdd;
  final ValueChanged<String> onSearchChanged;

  const _Header({required this.searchCtrl, required this.onAdd, required this.onSearchChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchCtrl,
            onChanged: onSearchChanged,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Buscar rol…',
            ),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Nuevo'),
        ),
      ],
    );
  }
}

class _RoleTile extends StatelessWidget {
  final RoleModel role;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Future<void> Function() onPermissions;
  final Future<void> Function() onUsers;

  const _RoleTile({
    required this.role,
    required this.onEdit,
    required this.onDelete,
    required this.onPermissions,
    required this.onUsers,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.admin_panel_settings_outlined),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'guard: ${role.guardName}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Usuarios con este rol',
              onPressed: onUsers,
              icon: const Icon(Icons.people_outline),
            ),
            IconButton(
              tooltip: 'Permisos',
              onPressed: onPermissions,
              icon: const Icon(Icons.lock_outline),
            ),
            IconButton(
              tooltip: 'Editar',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Eliminar',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 40),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }
}
