class Cliente {
  final int id;
  final int? tipoCedulaId;
  final String? cedula;
  final String nombre;
  final String? apellido1;
  final String? apellido2;
  final String? telefono;
  final String? email;
  final String? direccion;

  Cliente({
    required this.id,
    required this.nombre,
    this.tipoCedulaId,
    this.cedula,
    this.apellido1,
    this.apellido2,
    this.telefono,
    this.email,
    this.direccion,
  });

  String get nombreCompleto {
    final parts = <String>[
      nombre,
      if ((apellido1 ?? '').trim().isNotEmpty) apellido1!.trim(),
      if ((apellido2 ?? '').trim().isNotEmpty) apellido2!.trim(),
    ];
    return parts.join(' ').trim();
  }

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: (json['id'] as num).toInt(),
      tipoCedulaId: json['tipo_cedula_id'] is num ? (json['tipo_cedula_id'] as num).toInt() : null,
      cedula: json['cedula']?.toString(),
      nombre: (json['nombre'] ?? '').toString(),
      apellido1: json['apellido1']?.toString(),
      apellido2: json['apellido2']?.toString(),
      telefono: json['telefono']?.toString(),
      email: json['email']?.toString(),
      direccion: json['direccion']?.toString(),
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'tipo_cedula_id': tipoCedulaId,
      'cedula': cedula,
      'nombre': nombre,
      'apellido1': apellido1,
      'apellido2': apellido2,
      'telefono': telefono,
      'email': email,
      'direccion': direccion,
    }..removeWhere((k, v) => v == null);
  }

  Cliente copyWith({
    int? id,
    int? tipoCedulaId,
    String? cedula,
    String? nombre,
    String? apellido1,
    String? apellido2,
    String? telefono,
    String? email,
    String? direccion,
  }) {
    return Cliente(
      id: id ?? this.id,
      tipoCedulaId: tipoCedulaId ?? this.tipoCedulaId,
      cedula: cedula ?? this.cedula,
      nombre: nombre ?? this.nombre,
      apellido1: apellido1 ?? this.apellido1,
      apellido2: apellido2 ?? this.apellido2,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      direccion: direccion ?? this.direccion,
    );
  }
}
