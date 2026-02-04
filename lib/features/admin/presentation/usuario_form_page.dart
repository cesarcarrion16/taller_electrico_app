import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_session_controller.dart';
import '../../../core/widgets/app_dialogs.dart';
import 'admin_providers.dart';
import '../domain/admin_models.dart';

/// Formulario para crear/editar usuarios.
///
/// Endpoints esperados en backend (Laravel):
/// - POST   /api/usuarios
/// - PUT    /api/usuarios/{id}
/// - DELETE /api/usuarios/{id}
///
/// Payload sugerido:
/// { nombre, usuario, email, password?, activo?, role_ids? }
class UsuarioFormPage extends ConsumerStatefulWidget {
  const UsuarioFormPage({super.key, this.userId});

  final int? userId;

  @override
  ConsumerState<UsuarioFormPage> createState() => _UsuarioFormPageState();
}

class _UsuarioFormPageState extends ConsumerState<UsuarioFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nombre = TextEditingController();
  final _usuario = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();

  bool _activo = true;
  bool _loading = false;
  bool _sinEmail = false;

  final Set<int> _roleIds = <int>{};

  @override
  void initState() {
    super.initState();
    _loadIfEditing();
  }

  Future<void> _loadIfEditing() async {
    if (widget.userId == null || widget.userId == 0) return;
    // Intentamos llenar desde la lista ya cargada si existe.
    final list = ref.read(usuariosControllerProvider).valueOrNull;
    final found = list?.where((e) => e.id == widget.userId).cast<AdminUser?>().firstWhere(
          (e) => e != null,
          orElse: () => null,
        );
    if (found != null) {
      _nombre.text = found.nombre ?? '';
      _usuario.text = found.usuario ?? '';
      _email.text = found.email ?? '';
      _sinEmail = (found.email == null || found.email!.trim().isEmpty);
      _activo = found.activo ?? true;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nombre.dispose();
    _usuario.dispose();
    _email.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  bool get _isEditing => (widget.userId ?? 0) > 0;

  String? _req(String? v) {
    if (v == null || v.trim().isEmpty) return 'Requerido';
    return null;
  }

  String? _emailValidator(String? v) {
    if (_sinEmail) return null;
    if (v == null || v.trim().isEmpty) return 'Requerido';
    final s = v.trim();
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
    return ok ? null : 'Email inválido';
  }

  String? _passwordValidator(String? v) {
    if (_isEditing) {
      // En edición, contraseña es opcional.
      if (v == null || v.isEmpty) return null;
    }
    if (!_isEditing && (v == null || v.isEmpty)) return 'Requerido';
    if (v != null && v.isNotEmpty && v.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  bool _formLooksValid() {
    // validación liviana para habilitar botón
    if (_nombre.text.trim().isEmpty) return false;
    if (_usuario.text.trim().isEmpty) return false;
    if (!_sinEmail) {
      if (_email.text.trim().isEmpty) return false;
      if (_emailValidator(_email.text) != null) return false;
    }
    if (_passwordValidator(_password.text) != null) return false;
    if ((_password.text.isNotEmpty || !_isEditing) && _password.text != _password2.text) {
      return false;
    }
    return true;
  }

  Future<void> _save() async {
    final session = ref.read(authSessionProvider);
    final canCreate = session.can('crear_usuarios');
    final canEdit = session.can('editar_usuarios');
    if (!_isEditing && !canCreate) {
      await AppDialogs.alert(context, title: 'Sin permiso', message: 'No tenés permiso para crear usuarios.');
      return;
    }
    if (_isEditing && !canEdit) {
      await AppDialogs.alert(context, title: 'Sin permiso', message: 'No tenés permiso para editar usuarios.');
      return;
    }

    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return;
    if ((_password.text.isNotEmpty || !_isEditing) && _password.text != _password2.text) {
      await AppDialogs.alert(context, title: 'Validación', message: 'Las contraseñas no coinciden.');
      return;
    }

    setState(() => _loading = true);
    try {
      final repo = ref.read(adminRepositoryProvider);
      final payload = <String, dynamic>{
        'nombre': _nombre.text.trim(),
        'usuario': _usuario.text.trim(),
        'email': _sinEmail ? null : _email.text.trim(),
        'activo': _activo,
        'role_ids': _roleIds.toList(),
      };
      if (_password.text.isNotEmpty || !_isEditing) {
        payload['password'] = _password.text;
      }

      if (_isEditing) {
        await repo.updateUsuario(widget.userId!, payload);
      } else {
        await repo.createUsuario(payload);
      }

      // Recarga lista
      await ref.read(usuariosControllerProvider.notifier).refresh();

      if (mounted) {
        await AppDialogs.alert(
          context,
          title: 'Listo',
          message: _isEditing ? 'Usuario actualizado.' : 'Usuario creado.',
        );
        context.go('/usuarios');
      }
    } catch (e) {
      if (mounted) {
        await AppDialogs.alert(
          context,
          title: 'Error',
          message: 'No se pudo guardar el usuario.\n${e.toString()}',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancel() async {
    context.go('/usuarios');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    final canSee = session.can('ver_usuarios');
    if (!canSee) {
      return const Center(child: Text('Sin permiso para ver usuarios'));
    }

    final asyncRoles = ref.watch(rolesControllerProvider);

    final width = MediaQuery.sizeOf(context).width;
    final maxW = width >= 1100 ? 900.0 : double.infinity;

    final saveEnabled = !_loading && _formLooksValid();

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxW),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: _nombre,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                          border: OutlineInputBorder(),
                        ),
                        validator: _req,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _usuario,
                        decoration: const InputDecoration(
                          labelText: 'Usuario *',
                          border: OutlineInputBorder(),
                        ),
                        validator: _req,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _email,
                              enabled: !_sinEmail,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
                              ),
                              validator: _emailValidator,
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _sinEmail,
                                onChanged: (v) {
                                  setState(() {
                                    _sinEmail = v ?? false;
                                    if (_sinEmail) _email.clear();
                                  });
                                },
                              ),
                              const Text('Sin correo'),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _activo,
                        onChanged: (v) => setState(() => _activo = v),
                        title: const Text('Activo'),
                      ),
                      const SizedBox(height: 12),

                      // Roles
                      asyncRoles.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: LinearProgressIndicator(),
                        ),
                        error: (e, _) => Text(
                          'No se pudieron cargar roles: $e',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        data: (roles) {
                          if (roles.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Roles',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: roles.map((r) {
                                  final selected = _roleIds.contains(r.id);
                                  return FilterChip(
                                    label: Text(r.nombre),
                                    selected: selected,
                                    onSelected: (v) {
                                      setState(() {
                                        if (v) {
                                          _roleIds.add(r.id);
                                        } else {
                                          _roleIds.remove(r.id);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 14),
                      Text(
                        _isEditing
                            ? 'Contraseña (opcional)'
                            : 'Contraseña *',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: _isEditing ? 'Nueva contraseña' : 'Contraseña',
                          border: const OutlineInputBorder(),
                        ),
                        validator: _passwordValidator,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password2,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) {
                          if ((_password.text.isNotEmpty || !_isEditing) && (v ?? '') != _password.text) {
                            return 'No coincide';
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 90),
                    ],
                  ),
                ),
              ),
              // Footer botones
              SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: _loading ? null : _cancel,
                          icon: const Icon(Icons.close),
                          label: const Text(
                            'Cancelar',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: saveEnabled ? _save : null,
                          icon: const Icon(Icons.save),
                          label: Text(
                            _loading ? 'Guardando...' : 'Guardar',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
