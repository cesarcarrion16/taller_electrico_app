import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/rbac_models.dart';
import '../domain/paging.dart';
import 'rbac_repository.dart';

final rbacRepositoryProvider = Provider<RbacRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return RbacRepository(dio);
});

// Listados
final rolesProvider = FutureProvider<List<RoleModel>>((ref) async {
  final repo = ref.watch(rbacRepositoryProvider);
  final res = await repo.listRoles();
  if (res.success) return res.data ?? const [];
  throw Exception(res.message ?? 'No se pudieron cargar roles');
});

final permissionsProvider = FutureProvider<List<PermissionModel>>((ref) async {
  final repo = ref.watch(rbacRepositoryProvider);
  final res = await repo.listPermissions();
  if (res.success) return res.data ?? const [];
  throw Exception(res.message ?? 'No se pudieron cargar permisos');
});

/// Usuarios paginados + búsqueda.
/// Nota: si el backend no pagina, igual funciona y pagina localmente.
final usersPagedProvider = FutureProvider.family<({List<UserModel> items, int page, int perPage, int? total}), UsersQuery>((ref, q) async {
  final repo = ref.watch(rbacRepositoryProvider);
  final res = await repo.listUsersPaged(query: q.query, page: q.page, perPage: q.perPage);
  if (res.success) return res.data ?? (items: const <UserModel>[], page: q.page, perPage: q.perPage, total: 0);
  throw Exception(res.message ?? 'No se pudieron cargar usuarios');
});

/// Usuarios por rol (si el backend expone /api/roles/{id}/usuarios).
final roleUsersPagedProvider = FutureProvider.family<({List<UserModel> items, int page, int perPage, int? total}), RoleUsersQuery>((ref, q) async {
  final repo = ref.watch(rbacRepositoryProvider);
  final res = await repo.listUsersByRole(roleId: q.roleId, query: q.query, page: q.page, perPage: q.perPage);
  if (res.success) return res.data ?? (items: const <UserModel>[], page: q.page, perPage: q.perPage, total: 0);
  throw Exception(res.message ?? 'No se pudieron cargar usuarios del rol');
});

// Detalles
final rolePermissionsProvider = FutureProvider.family<List<PermissionModel>, int>((ref, roleId) async {
  final repo = ref.watch(rbacRepositoryProvider);
  final res = await repo.getRolePermissions(roleId);
  if (res.success) return res.data ?? const [];
  throw Exception(res.message ?? 'No se pudieron cargar permisos del rol');
});

final userRolesProvider = FutureProvider.family<List<RoleModel>, int>((ref, userId) async {
  final repo = ref.watch(rbacRepositoryProvider);
  final res = await repo.getUserRoles(userId);
  if (res.success) return res.data ?? const [];
  throw Exception(res.message ?? 'No se pudieron cargar roles del usuario');
});
