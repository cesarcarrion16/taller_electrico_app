import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'clientes_repository.dart';

final clientesRepositoryProvider = Provider<ClientesRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ClientesRepository(dio);
});
