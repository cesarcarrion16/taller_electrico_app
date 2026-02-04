import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import 'cliente_repository.dart';

final clienteRepositoryProvider = Provider<ClienteRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ClienteRepository(dio);
});
