import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/rbac_providers.dart';
import '../../domain/rbac_models.dart';
import '../widgets/permission_gate.dart';

class RolePermissionsPage extends ConsumerStatefulWidget {
  final int? roleId;
  const RolePermissionsPage({super.key, required this.roleId});

  @override
  ConsumerState<RolePermissionsPage> createState() =>
      _RolePermissionsPageState();
}

class _RolePermissionsPageState extends ConsumerState<RolePermissionsPage> {
  final Map<int, bool> _selected = {};
  bool _bootstrapped = false;

  @override
  Widget build(BuildContext context) {
    final roleId = widget.roleId;

    return PermissionGate(
      requiredPermission: 'ver_roles',
      child: (roleId == null)
          ? const Center(child: Text('Rol inválido'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Permisos del rol #$roleId',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _save(context, roleId),
                        icon: const Icon(Icons.save),
                        label: const Text('Guardar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _PermissionsBody(
                      roleId: roleId,
                      selected: _selected,
                      bootstrapped: _bootstrapped,
                      onBootstrap: (allPerms, rolePerms) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted || _bootstrapped) return;

                          final ids = rolePerms.map((p) => p.id).toSet();
                          setState(() {
                            for (final p in allPerms) {
                              _selected[p.id] = ids.contains(p.id);
                            }
                            _bootstrapped = true;
                          });
                        });
                      },
                      onToggle: (permId, value) {
                        setState(() => _selected[permId] = value);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _save(BuildContext context, int roleId) async {
    final selectedIds = _selected.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final repo = ref.read(rbacRepositoryProvider);
    final res = await repo.syncRolePermissions(
      roleId: roleId,
      permissions: selectedIds,
    );

    if (!mounted) return;

    if (res.success) {
      ref.invalidate(rolePermissionsProvider(roleId));
      // ✅ Importante: no mostrar SnackBar aquí justo antes de navegar.
      // En Web puede disparar: "Looking up a deactivated widget's ancestor is unsafe.".
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? 'No se pudo guardar')),
      );
    }
  }
}

class _PermissionsBody extends ConsumerWidget {
  final int roleId;
  final Map<int, bool> selected;
  final bool bootstrapped;

  final void Function(
    List<PermissionModel> allPerms,
    List<PermissionModel> rolePerms,
  )
  onBootstrap;
  final void Function(int permId, bool value) onToggle;

  const _PermissionsBody({
    required this.roleId,
    required this.selected,
    required this.bootstrapped,
    required this.onBootstrap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allPermsAsync = ref.watch(permissionsProvider);
    final rolePermsAsync = ref.watch(rolePermissionsProvider(roleId));

    return allPermsAsync.when(
      data: (allPerms) {
        return rolePermsAsync.when(
          data: (rolePerms) {
            if (!bootstrapped) onBootstrap(allPerms, rolePerms);

            if (allPerms.isEmpty) {
              return const Center(child: Text('No hay permisos configurados'));
            }

            final groups = _groupPermissions(allPerms);

            return ListView(
              children: [
                for (final entry in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Card(
                    child: Column(
                      children: [
                        for (final perm in entry.value)
                          CheckboxListTile(
                            value: selected[perm.id] ?? false,
                            title: Text(perm.name),
                            onChanged: (v) => onToggle(perm.id, v ?? false),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }

  Map<String, List<PermissionModel>> _groupPermissions(
    List<PermissionModel> permissions,
  ) {
    String groupOf(String name) {
      final n = name.toLowerCase();
      const prefixes = [
        'ver_',
        'crear_',
        'editar_',
        'eliminar_',
        'anular_',
        'aprobar_',
        'gestionar_',
      ];
      for (final p in prefixes) {
        if (n.startsWith(p)) return p.replaceAll('_', '').toUpperCase();
      }
      return 'OTROS';
    }

    final map = <String, List<PermissionModel>>{};
    for (final p in permissions) {
      final g = groupOf(p.name);
      map.putIfAbsent(g, () => []).add(p);
    }

    for (final list in map.values) {
      list.sort((a, b) => a.name.compareTo(b.name));
    }

    final orderedKeys = map.keys.toList()
      ..sort((a, b) {
        const order = [
          'VER',
          'CREAR',
          'EDITAR',
          'ELIMINAR',
          'ANULAR',
          'APROBAR',
          'GESTIONAR',
          'OTROS',
        ];
        final ia = order.indexOf(a);
        final ib = order.indexOf(b);
        if (ia == -1 && ib == -1) return a.compareTo(b);
        if (ia == -1) return 1;
        if (ib == -1) return -1;
        return ia.compareTo(ib);
      });

    final ordered = <String, List<PermissionModel>>{};
    for (final k in orderedKeys) {
      ordered[k] = map[k]!;
    }
    return ordered;
  }
}
