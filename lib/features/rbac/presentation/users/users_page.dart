import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/rbac_providers.dart';
import '../../domain/rbac_models.dart';
import '../../domain/paging.dart';
import '../widgets/permission_gate.dart';
import '../../../../core/widgets/shimmer.dart';

class UsersPage extends ConsumerStatefulWidget {
  const UsersPage({super.key});

  @override
  ConsumerState<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends ConsumerState<UsersPage> {
  final _searchCtrl = TextEditingController();
  int _page = 1;
  static const int _perPage = 20;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = UsersQuery(query: _searchCtrl.text.trim(), page: _page, perPage: _perPage);

    return PermissionGate(
      requiredPermission: 'ver_usuarios',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {
                      _page = 1;
                    }),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Buscar usuario (nombre o correo)…',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () => _openUserDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ref.watch(usersPagedProvider(query)).when(
                    data: (paged) {
                      final items = paged.items;
                      final total = paged.total;
                      final totalPages = (total == null || total == 0)
                          ? null
                          : ((total / _perPage).ceil().clamp(1, 999999));

                      if (items.isEmpty) {
                        return const Center(child: Text('No hay usuarios para mostrar'));
                      }

                      return Column(
                        children: [
                          Expanded(
                            child: ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (context, i) {
                                final u = items[i];
                                return _UserTile(
                                  user: u,
                                  onRoles: () async {
                                    final updated = await context.push<bool>('/usuarios/${u.id}/roles');
                                    if (!mounted) return;
                                    if (updated == true) {
                                      // Invalida todas las páginas cacheadas del family
                                      ref.invalidate(usersPagedProvider);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Roles actualizados correctamente')),
                                      );
                                    }
                                  },
                                  onViewRoles: () => _viewRoles(context, u),
                                  onEdit: () => _openUserDialog(context, user: u),
                                  onResetPassword: () => _resetPassword(context, u),
                                  onToggleActive: u.active == null ? null : () => _toggleActive(context, u),
                                  onDelete: () => _confirmDelete(context, u),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          _PaginationBar(
                            page: _page,
                            perPage: _perPage,
                            total: total,
                            totalPages: totalPages,
                            currentCount: items.length,
                            onPrev: _page > 1
                                ? () => setState(() {
                                      _page -= 1;
                                    })
                                : null,
                            onNext: (totalPages == null)
                                ? (items.length == _perPage
                                    ? () => setState(() {
                                          _page += 1;
                                        })
                                    : null)
                                : (_page < totalPages
                                    ? () => setState(() {
                                          _page += 1;
                                        })
                                    : null),
                          ),
                        ],
                      );
                    },
                    loading: () => const ShimmerList(),
                    error: (e, _) => _ErrorView(
                      message: e.toString(),
                      onRetry: () => ref.invalidate(usersPagedProvider(query)),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _viewRoles(BuildContext context, UserModel user) async {
  final repo = ref.read(rbacRepositoryProvider);

  // ✅ Cargamos ANTES de abrir el diálogo para evitar builders ejecutándose
  // cuando el diálogo ya se está cerrando (causa típica de:
  // "Looking up a deactivated widget's ancestor is unsafe." en Web).
  final res = await repo.getUserRoles(user.id);
  if (!mounted) return;

  await showDialog(
    context: context,
    builder: (ctx) {
      final roles = (res.success ? (res.data ?? const <RoleModel>[]) : const <RoleModel>[]);
      return AlertDialog(
        title: Text('Roles de ${user.name}'),
        content: !res.success
            ? Text(res.message ?? 'No se pudieron cargar los roles')
            : (roles.isEmpty
                ? const Text('Este usuario no tiene roles asignados.')
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: roles.map((r) => Chip(label: Text(r.name))).toList(),
                  )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Navegamos fuera del contexto del diálogo (post-frame) para seguridad.
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                context.go('/usuarios/${user.id}/roles');
              });
            },
            child: const Text('Editar roles'),
          ),
        ],
      );
    },
  );
}

  Future<void> _openUserDialog(BuildContext context, {UserModel? user}) async {
    final isEdit = user != null;
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final passCtrl = TextEditingController();
    final pass2Ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEdit ? 'Editar usuario' : 'Crear usuario'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Correo'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  decoration: InputDecoration(
                    labelText: isEdit ? 'Nueva contraseña (opcional)' : 'Contraseña',
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: pass2Ctrl,
                  decoration: const InputDecoration(labelText: 'Confirmar contraseña'),
                  obscureText: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(isEdit ? 'Guardar' : 'Crear')),
          ],
        );
      },
    );

    if (ok != true) return;

    final payload = <String, dynamic>{
      'name': nameCtrl.text.trim(),
      'email': emailCtrl.text.trim(),
    };

    final pass = passCtrl.text.trim();
    final pass2 = pass2Ctrl.text.trim();
    if (pass.isNotEmpty || pass2.isNotEmpty) {
      if (pass != pass2) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Las contraseñas no coinciden')));
        return;
      }
      payload['password'] = pass;
      payload['password_confirmation'] = pass2;
    }

    final repo = ref.read(rbacRepositoryProvider);
    final res = isEdit
        ? await repo.updateUser(user.id, payload)
        : await repo.createUser(payload);

    if (!mounted) return;

    if (res.success) {
      ref.invalidate(usersPagedProvider);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Guardado')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'No se pudo guardar')));
    }
  }

  Future<void> _resetPassword(BuildContext context, UserModel user) async {
    final passCtrl = TextEditingController();
    final pass2Ctrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset password: ${user.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passCtrl,
              decoration: const InputDecoration(labelText: 'Nueva contraseña'),
              obscureText: true,
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pass2Ctrl,
              decoration: const InputDecoration(labelText: 'Confirmar contraseña'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    );

    if (ok != true) return;

    final pass = passCtrl.text.trim();
    final pass2 = pass2Ctrl.text.trim();
    if (pass.isEmpty || pass2.isEmpty || pass != pass2) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña inválida')));
      return;
    }

    final repo = ref.read(rbacRepositoryProvider);
    final res = await repo.updateUser(user.id, {
      'password': pass,
      'password_confirmation': pass2,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? (res.success ? 'Actualizado' : 'No se pudo'))));
  }

  Future<void> _toggleActive(BuildContext context, UserModel user) async {
    final newValue = !(user.active ?? true);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(newValue ? 'Activar usuario' : 'Desactivar usuario'),
        content: Text('¿Seguro que querés ${newValue ? 'activar' : 'desactivar'} a "${user.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton.tonal(onPressed: () => Navigator.pop(ctx, true), child: const Text('Confirmar')),
        ],
      ),
    );

    if (ok != true) return;

    // Intentamos actualizar usando campos comunes.
    // Si tu backend usa uno en específico, funcionará igual.
    final repo = ref.read(rbacRepositoryProvider);
    final payload = <String, dynamic>{
      'activo': newValue,
      'is_active': newValue,
      'active': newValue,
    };
    final res = await repo.updateUser(user.id, payload);

    if (!mounted) return;

    if (res.success) {
      ref.invalidate(usersPagedProvider);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Actualizado')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'No se pudo actualizar')));
    }
  }

  Future<void> _confirmDelete(BuildContext context, UserModel user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text('¿Seguro que querés eliminar a "${user.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton.tonal(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
        ],
      ),
    );

    if (ok != true) return;

    final repo = ref.read(rbacRepositoryProvider);
    final res = await repo.deleteUser(user.id);

    if (!mounted) return;

    if (res.success) {
      ref.invalidate(usersPagedProvider);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'Eliminado')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message ?? 'No se pudo eliminar')));
    }
  }
}

class _UserTile extends StatelessWidget {
  final UserModel user;
  final Future<void> Function() onRoles;
  final VoidCallback onViewRoles;
  final VoidCallback onEdit;
  final VoidCallback onResetPassword;
  final VoidCallback? onToggleActive;
  final VoidCallback onDelete;

  const _UserTile({
    required this.user,
    required this.onRoles,
    required this.onViewRoles,
    required this.onEdit,
    required this.onResetPassword,
    required this.onToggleActive,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final subtitle = user.email.isNotEmpty ? user.email : '—';
    final active = user.active;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.person_outline),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          user.name.isNotEmpty ? user.name : 'Usuario #${user.id}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (active != null) ...[
                        const SizedBox(width: 10),
                        Chip(
                          label: Text(active ? 'Activo' : 'Inactivo'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            IconButton(tooltip: 'Ver roles', onPressed: onViewRoles, icon: const Icon(Icons.badge_outlined)),
            IconButton(tooltip: 'Asignar roles', onPressed: onRoles, icon: const Icon(Icons.admin_panel_settings_outlined)),
            IconButton(tooltip: 'Editar', onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
            PopupMenuButton<String>(
              tooltip: 'Acciones',
              onSelected: (v) {
                if (v == 'reset') onResetPassword();
                if (v == 'toggle' && onToggleActive != null) onToggleActive!();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'reset', child: Text('Reset password')),
                if (onToggleActive != null)
                  PopupMenuItem(value: 'toggle', child: Text(active == true ? 'Desactivar' : 'Activar')),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
              ],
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

class _PaginationBar extends StatelessWidget {
  final int page;
  final int perPage;
  final int? total;
  final int? totalPages;
  final int currentCount;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const _PaginationBar({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
    required this.currentCount,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final label = (totalPages == null)
        ? 'Página $page'
        : 'Página $page de $totalPages';

    final rangeLabel = (total == null)
        ? '$currentCount items'
        : '${((page - 1) * perPage) + 1}–${((page - 1) * perPage + currentCount).clamp(0, total!)} de $total';

    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(width: 10),
        Expanded(child: Text(rangeLabel, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis)),
        IconButton(onPressed: onPrev, tooltip: 'Anterior', icon: const Icon(Icons.chevron_left)),
        IconButton(onPressed: onNext, tooltip: 'Siguiente', icon: const Icon(Icons.chevron_right)),
      ],
    );
  }
}
