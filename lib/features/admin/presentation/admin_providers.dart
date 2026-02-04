import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../../core/providers.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return AdminRepository(dio);
});

class _ListController<T> extends StateNotifier<AsyncValue<List<T>>> {
  _ListController(this._loader) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Future<List<T>> Function() _loader;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final items = await _loader();
      state = AsyncValue.data(items);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final usuariosControllerProvider =
    StateNotifierProvider<
      _ListController<AdminUser>,
      AsyncValue<List<AdminUser>>
    >((ref) {
      final repo = ref.watch(adminRepositoryProvider);
      return _ListController<AdminUser>(() => repo.fetchUsuarios());
    });

final rolesControllerProvider =
    StateNotifierProvider<
      _ListController<AdminRole>,
      AsyncValue<List<AdminRole>>
    >((ref) {
      final repo = ref.watch(adminRepositoryProvider);
      return _ListController<AdminRole>(() => repo.fetchRoles());
    });

final permisosControllerProvider =
    StateNotifierProvider<
      _ListController<AdminPermission>,
      AsyncValue<List<AdminPermission>>
    >((ref) {
      final repo = ref.watch(adminRepositoryProvider);
      return _ListController<AdminPermission>(() => repo.fetchPermisos());
    });
