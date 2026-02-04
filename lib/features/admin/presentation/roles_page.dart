import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_session_controller.dart';
import 'admin_providers.dart';

class RolesPage extends ConsumerStatefulWidget {
  const RolesPage({super.key});

  @override
  ConsumerState<RolesPage> createState() => _RolesPageState();
}

class _RolesPageState extends ConsumerState<RolesPage> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    if (!session.can('ver_roles')) {
      return const Center(child: Text('Sin permiso para ver roles'));
    }

    final asyncRoles = ref.watch(rolesControllerProvider);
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
                    hintText: 'Buscar rol',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: 'Refrescar',
                onPressed: () => ref
                    .read(rolesControllerProvider.notifier)
                    .refresh(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: asyncRoles.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorBox(
                message:
                    'No se pudieron cargar los roles. Verificá que el backend tenga /api/roles y permisos.',
                details: e.toString(),
              ),
              data: (roles) {
                final q = _q.text.trim().toLowerCase();
                final filtered = q.isEmpty
                    ? roles
                    : roles
                        .where((r) => r.nombre.toLowerCase().contains(q))
                        .toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('No hay roles'));
                }

                if (isNarrow) {
                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final r = filtered[i];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.admin_panel_settings),
                          title: Text(r.nombre),
                          subtitle: Text(r.descripcion ?? '-'),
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
                        .map((r) => DataRow(cells: [
                              DataCell(Text(r.id.toString())),
                              DataCell(Text(r.nombre)),
                              DataCell(Text(r.descripcion ?? '-')),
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
