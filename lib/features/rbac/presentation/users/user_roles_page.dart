import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/rbac_providers.dart';
import '../../domain/rbac_models.dart';
import '../widgets/permission_gate.dart';

class UserRolesPage extends ConsumerStatefulWidget {
  final int? userId;
  const UserRolesPage({super.key, required this.userId});

  @override
  ConsumerState<UserRolesPage> createState() => _UserRolesPageState();
}

class _UserRolesPageState extends ConsumerState<UserRolesPage> {
  final Map<int, bool> _selected = {};
  bool _bootstrapped = false;

  @override
  Widget build(BuildContext context) {
    final userId = widget.userId;

    return PermissionGate(
      requiredPermission: 'ver_usuarios',
      child: (userId == null)
          ? const Center(child: Text('Usuario inválido'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Roles del usuario #$userId',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _save(context, userId),
                        icon: const Icon(Icons.save),
                        label: const Text('Guardar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _RolesBody(
                      userId: userId,
                      selected: _selected,
                      bootstrapped: _bootstrapped,
                      onBootstrap: (allRoles, userRoles) {
                        // ✅ Bootstrap fuera del build (post-frame)
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted || _bootstrapped) return;

                          final ids = userRoles.map((r) => r.id).toSet();
                          setState(() {
                            for (final r in allRoles) {
                              _selected[r.id] = ids.contains(r.id);
                            }
                            _bootstrapped = true;
                          });
                        });
                      },
                      onToggle: (roleId, value) {
                        setState(() {
                          _selected[roleId] = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _save(BuildContext context, int userId) async {
    final selectedIds = _selected.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();

    final repo = ref.read(rbacRepositoryProvider);
    final res = await repo.syncUserRoles(userId: userId, roles: selectedIds);

    if (!mounted) return;

    if (res.success) {
      ref.invalidate(userRolesProvider(userId));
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

class _RolesBody extends ConsumerWidget {
  final int userId;
  final Map<int, bool> selected;
  final bool bootstrapped;

  final void Function(List<RoleModel> allRoles, List<RoleModel> userRoles)
  onBootstrap;
  final void Function(int roleId, bool value) onToggle;

  const _RolesBody({
    required this.userId,
    required this.selected,
    required this.bootstrapped,
    required this.onBootstrap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rolesAsync = ref.watch(rolesProvider);
    final userRolesAsync = ref.watch(userRolesProvider(userId));

    return rolesAsync.when(
      data: (allRoles) {
        return userRolesAsync.when(
          data: (userRoles) {
            if (!bootstrapped) {
              onBootstrap(allRoles, userRoles);
            }

            if (allRoles.isEmpty) {
              return const Center(child: Text('No hay roles configurados'));
            }

            allRoles.sort((a, b) => a.name.compareTo(b.name));

            return ListView(
              children: [
                Card(
                  child: Column(
                    children: [
                      for (final role in allRoles)
                        CheckboxListTile(
                          value: selected[role.id] ?? false,
                          title: Text(role.name),
                          subtitle: Text('guard: ${role.guardName}'),
                          onChanged: (v) => onToggle(role.id, v ?? false),
                        ),
                    ],
                  ),
                ),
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
}
