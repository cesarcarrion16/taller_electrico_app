import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/rbac_providers.dart';
import '../../domain/rbac_models.dart';
import '../widgets/permission_gate.dart';

class PermissionsPage extends ConsumerStatefulWidget {
  const PermissionsPage({super.key});

  @override
  ConsumerState<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends ConsumerState<PermissionsPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      requiredPermission: 'ver_permisos',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar permiso…',
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ref.watch(permissionsProvider).when(
                data: (perms) {
                  final q = _searchCtrl.text.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? perms
                      : perms.where((p) => p.name.toLowerCase().contains(q)).toList();

                  if (filtered.isEmpty) {
                    return const Center(child: Text('No hay permisos para mostrar'));
                  }

                  // Orden natural
                  filtered.sort((a, b) => a.name.compareTo(b.name));

                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) => _PermTile(perm: filtered[i]),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorView(message: e.toString(), onRetry: () => ref.invalidate(permissionsProvider)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermTile extends StatelessWidget {
  final PermissionModel perm;

  const _PermTile({required this.perm});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.lock_outline),
      title: Text(perm.name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('guard: ${perm.guardName}'),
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
