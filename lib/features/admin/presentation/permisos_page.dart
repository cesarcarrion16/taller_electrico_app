import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_session_controller.dart';
import 'admin_providers.dart';

class PermisosPage extends ConsumerStatefulWidget {
  const PermisosPage({super.key});

  @override
  ConsumerState<PermisosPage> createState() => _PermisosPageState();
}

class _PermisosPageState extends ConsumerState<PermisosPage> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (!session.can('ver_permisos')) {
      return const Center(child: Text('Sin permiso para ver permisos'));
    }

    final asyncPerms = ref.watch(permisosControllerProvider);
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
                    hintText: 'Buscar permiso',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Refrescar',
                onPressed: () => ref
                    .read(permisosControllerProvider.notifier)
                    .refresh(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: asyncPerms.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorBox(
                message:
                    'No se pudieron cargar los permisos. Verificá que el backend tenga /api/permisos y permisos.',
                details: e.toString(),
              ),
              data: (perms) {
                final q = _q.text.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? perms
                    : perms
                        .where((p) => p.nombre.toLowerCase().contains(q))
                        .toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No hay permisos'));
                }

                if (isNarrow) {
                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final p = filtered[i];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.vpn_key),
                          title: Text(p.nombre),
                          subtitle: Text(p.descripcion ?? '-'),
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
                      DataColumn(label: Text('Descripción')),
                    ],
                    rows: filtered
                        .map((p) => DataRow(cells: [
                              DataCell(Text(p.id.toString())),
                              DataCell(Text(p.nombre)),
                              DataCell(Text(p.descripcion ?? '-')),
                            ]))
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
