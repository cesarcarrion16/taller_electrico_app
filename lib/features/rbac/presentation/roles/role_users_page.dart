import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/rbac_providers.dart';
import '../../domain/paging.dart';
import '../../domain/rbac_models.dart';
import '../widgets/permission_gate.dart';

class RoleUsersPage extends ConsumerStatefulWidget {
  final int roleId;
  final String roleName;

  const RoleUsersPage({super.key, required this.roleId, required this.roleName});

  @override
  ConsumerState<RoleUsersPage> createState() => _RoleUsersPageState();
}

class _RoleUsersPageState extends ConsumerState<RoleUsersPage> {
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
    final q = RoleUsersQuery(roleId: widget.roleId, query: _searchCtrl.text.trim(), page: _page, perPage: _perPage);

    return PermissionGate(
      requiredPermission: 'ver_roles',
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {
                      _page = 1;
                    }),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Buscar usuario en "${widget.roleName}"…',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ref.watch(roleUsersPagedProvider(q)).when(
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
                                return _UserMiniTile(user: u);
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
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => _ErrorView(
                      message: e.toString(),
                      onRetry: () => ref.invalidate(roleUsersPagedProvider(q)),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserMiniTile extends StatelessWidget {
  final UserModel user;
  const _UserMiniTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.person_outline),
        title: Text(user.name.isNotEmpty ? user.name : 'Usuario #${user.id}', overflow: TextOverflow.ellipsis),
        subtitle: Text(user.email, overflow: TextOverflow.ellipsis),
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
    final label = (totalPages == null) ? 'Página $page' : 'Página $page de $totalPages';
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
