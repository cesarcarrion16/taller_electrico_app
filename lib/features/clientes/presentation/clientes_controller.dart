import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/api_result.dart';
import '../data/cliente_providers.dart';
import '../domain/cliente.dart';

final clientesControllerProvider =
    AsyncNotifierProvider<ClientesController, List<Cliente>>(
      ClientesController.new,
    );

class ClientesController extends AsyncNotifier<List<Cliente>> {
  late final repo = ref.read(clienteRepositoryProvider);

  @override
  Future<List<Cliente>> build() async {
    return _load();
  }

  Future<List<Cliente>> _load() async {
    final res = await repo.list();
    if (res.success) return res.data ?? const [];
    throw Exception(res.message ?? 'No se pudo cargar clientes');
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async => _load());
  }

  Future<ApiResult<Cliente?>> create(Cliente c) async {
    final res = await repo.create(c);
    if (res.success && res.data != null) {
      final current = state.valueOrNull ?? const [];
      state = AsyncData([res.data!, ...current]);
    }
    return res;
  }

  Future<ApiResult<Cliente?>> updateCliente(Cliente c) async {
    final res = await repo.update(c.id, c);
    if (res.success && res.data != null) {
      final current = state.valueOrNull ?? const [];
      final next = current.map((e) => e.id == c.id ? res.data! : e).toList();
      state = AsyncData(next);
    }
    return res;
  }

  Future<ApiResult<void>> delete(int id) async {
    final res = await repo.delete(id);
    if (res.success) {
      final current = state.valueOrNull ?? const [];
      state = AsyncData(current.where((e) => e.id != id).toList());
    }
    return res;
  }
}
