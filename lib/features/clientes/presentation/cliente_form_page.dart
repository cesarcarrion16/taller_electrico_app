import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/auth_session_controller.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../domain/cliente.dart';
import 'clientes_controller.dart';

class ClienteFormPage extends ConsumerStatefulWidget {
  final Cliente? initial;
  const ClienteFormPage({super.key, this.initial});

  @override
  ConsumerState<ClienteFormPage> createState() => _ClienteFormPageState();
}

class _ClienteFormPageState extends ConsumerState<ClienteFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _cedula;
  late final TextEditingController _nombre;
  late final TextEditingController _apellido1;
  late final TextEditingController _apellido2;
  late final TextEditingController _telefono;
  late final TextEditingController _email;
  late final TextEditingController _direccion;

  final _emailFocus = FocusNode();

  int? _tipoCedulaId;
  bool _sinCorreo = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    _tipoCedulaId = c?.tipoCedulaId;

    _cedula = TextEditingController(text: c?.cedula ?? '');
    _nombre = TextEditingController(text: c?.nombre ?? '');
    _apellido1 = TextEditingController(text: c?.apellido1 ?? '');
    _apellido2 = TextEditingController(text: c?.apellido2 ?? '');
    _telefono = TextEditingController(text: c?.telefono ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _direccion = TextEditingController(text: c?.direccion ?? '');

    _sinCorreo = (_email.text.trim().isEmpty);

    // Validación de email al salir del campo (web/desktop se siente mejor).
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus && mounted) {
        // Solo validar si el campo está habilitado
        if (!_sinCorreo) {
          _formKey.currentState?.validate();
          setState(() {});
        }
      }
    });

    // Para habilitar/deshabilitar el botón Guardar automáticamente
    for (final ctrl in [
      _cedula,
      _nombre,
      _apellido1,
      _apellido2,
      _telefono,
      _email,
      _direccion,
    ]) {
      ctrl.addListener(() {
        if (!mounted) return;
        // No forcemos validate() cada tecla; solo recalculamos estado del botón
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _cedula.dispose();
    _nombre.dispose();
    _apellido1.dispose();
    _apellido2.dispose();
    _telefono.dispose();
    _email.dispose();
    _direccion.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  String? _validateCedula(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return null; // opcional

    // Solo dígitos
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Solo números';
    }

    // Validación por tipo (alineada a CR de forma práctica)
    switch (_tipoCedulaId) {
      case 1: // Física: 9 dígitos, puede iniciar 1-9 (incluye 9)
        if (!RegExp(r'^[1-9]\d{8}$').hasMatch(value)) {
          return 'Cédula física inválida';
        }
        return null;
      case 2: // Jurídica: 10 dígitos (común)
        if (!RegExp(r'^\d{10}$').hasMatch(value)) {
          return 'Cédula jurídica inválida';
        }
        return null;
      case 3: // DIMEX: 11-12 dígitos (varía)
        if (!RegExp(r'^\d{11,12}$').hasMatch(value)) return 'DIMEX inválido';
        return null;
      case 4: // NITE: suele ser numérico (10 dígitos en muchos sistemas)
        if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'NITE inválido';
        return null;
      default:
        // Si no se selecciona tipo, solo validamos que sea numérica
        return null;
    }
  }

  String? _validateTelefono(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return null; // opcional

    // Requerimiento: marcar en rojo si meten letras
    if (!RegExp(r'^\d+$').hasMatch(value)) return 'Solo números';

    // CR típico 8 dígitos (puede dejarse más flexible)
    if (value.length < 8) return 'Teléfono incompleto';
    return null;
  }

  String? _validateEmail(String? v) {
    if (_sinCorreo) return null;
    final value = (v ?? '').trim();
    if (value.isEmpty) return null; // opcional si no se marca "sin correo"

    // Validación simple de formato
    final ok = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);
    if (!ok) return 'Email inválido';
    return null;
  }

  bool get _canSave {
    if (_isSaving) return false;

    // Campos requeridos: nombre siempre; cédula solo si se escribió (opcional)
    if (_nombre.text.trim().isEmpty) return false;

    // Si no hay tipo, cédula opcional. Si hay cédula, debe validar.
    final cedulaErr = _validateCedula(_cedula.text);
    if (cedulaErr != null) return false;

    final telErr = _validateTelefono(_telefono.text);
    if (telErr != null) return false;

    final emailErr = _validateEmail(_email.text);
    if (emailErr != null) return false;

    // Apellidos opcionales. Dirección opcional.
    return true;
  }

  Future<void> _save() async {
    // Muestra errores visuales si hay algo inválido
    final valid = _formKey.currentState!.validate();
    if (!valid) return;

    setState(() => _isSaving = true);

    final isEdit = widget.initial != null;

    final session = ref.read(authSessionProvider);
    final canCreate = session.can('crear_clientes');
    final canEdit = session.can('editar_clientes');

    if (!isEdit && !canCreate) {
      setState(() => _isSaving = false);
      await AppDialogs.alert(
        context,
        title: 'Sin permiso',
        message: 'No tienes permiso para crear clientes',
      );
      return;
    }
    if (isEdit && !canEdit) {
      setState(() => _isSaving = false);
      await AppDialogs.alert(
        context,
        title: 'Sin permiso',
        message: 'No tienes permiso para editar clientes',
      );
      return;
    }

    final payload = Cliente(
      id: widget.initial?.id ?? 0,
      tipoCedulaId: _tipoCedulaId,
      cedula: _cedula.text.trim().isEmpty ? null : _cedula.text.trim(),
      nombre: _nombre.text.trim(),
      apellido1: _apellido1.text.trim().isEmpty ? null : _apellido1.text.trim(),
      apellido2: _apellido2.text.trim().isEmpty ? null : _apellido2.text.trim(),
      telefono: _telefono.text.trim().isEmpty ? null : _telefono.text.trim(),
      email: _sinCorreo
          ? null
          : (_email.text.trim().isEmpty ? null : _email.text.trim()),
      direccion: _direccion.text.trim().isEmpty ? null : _direccion.text.trim(),
    );

    final ctrl = ref.read(clientesControllerProvider.notifier);
    final result = isEdit
        ? await ctrl.updateCliente(payload)
        : await ctrl.create(payload);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (result.success) {
      if (context.mounted) context.pop(true);
      return;
    }

    await AppDialogs.alert(
      context,
      title: 'No se pudo guardar',
      message: result.message ?? 'No se pudo guardar',
    );
  }

  void _cancel() {
    // Si no se puede hacer pop (web), volvemos al listado
    if (GoRouter.of(context).canPop()) {
      context.pop(false);
    } else {
      context.go('/clientes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

    final buttonTextStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
    );

    final buttonMinSize = const Size.fromHeight(54);

    const maxFormWidth = 950.0;

    return SafeArea(
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxFormWidth),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: _tipoCedulaId,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de cédula (opcional)',
                        ),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('Física')),
                          DropdownMenuItem(value: 2, child: Text('Jurídica')),
                          DropdownMenuItem(value: 3, child: Text('DIMEX')),
                          DropdownMenuItem(value: 4, child: Text('NITE')),
                        ],
                        onChanged: (v) => setState(() => _tipoCedulaId = v),
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _cedula,
                        decoration: const InputDecoration(labelText: 'Cédula'),
                        keyboardType: TextInputType.number,
                        validator: _validateCedula,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _nombre,
                        decoration: const InputDecoration(
                          labelText: 'Nombre *',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Requerido'
                            : null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _apellido1,
                        decoration: const InputDecoration(
                          labelText: 'Apellido 1',
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _apellido2,
                        decoration: const InputDecoration(
                          labelText: 'Apellido 2',
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _telefono,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono',
                        ),
                        keyboardType: TextInputType.phone,
                        validator: _validateTelefono,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _email,
                              focusNode: _emailFocus,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                              keyboardType: TextInputType.emailAddress,
                              enabled: !_sinCorreo,
                              validator: _validateEmail,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              Checkbox(
                                value: _sinCorreo,
                                onChanged: (v) {
                                  final nv = v ?? false;
                                  setState(() {
                                    _sinCorreo = nv;
                                    if (_sinCorreo) {
                                      _email.text = '';
                                    }
                                  });
                                  // Revalida para limpiar/mostrar errores
                                  _formKey.currentState?.validate();
                                },
                              ),
                              const Text('Sin correo'),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _direccion,
                        decoration: const InputDecoration(
                          labelText: 'Dirección (opcional)',
                        ),
                        maxLines: 3,
                      ),

                      const SizedBox(height: 90),
                    ],
                  ),
                ),
              ),
            ),

            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxFormWidth),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  width: double.infinity,
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _cancel,
                          style: FilledButton.styleFrom(
                            minimumSize: buttonMinSize,
                            textStyle: buttonTextStyle,
                          ),
                          icon: const Icon(Icons.close),
                          label: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _canSave ? _save : null,
                          style: FilledButton.styleFrom(
                            minimumSize: buttonMinSize,
                            textStyle: buttonTextStyle,
                          ),
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: Text(isEdit ? 'Guardar cambios' : 'Guardar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
