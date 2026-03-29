class Profesional {
  final int? id;
  final String nombre;
  final String apellido;
  final String email;
  final String telefono;
  final String especialidad;
  final String contrasena; 
  final String estado; 
  final DateTime? fechaRegistro;
  final String? codigoRegistro;

  // ELIMINADOS: fotoPerfil, documentoAcademico, universidad

  Profesional({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.telefono,
    required this.especialidad,
    this.contrasena = '',
    this.estado = 'pendiente',
    this.fechaRegistro,
    this.codigoRegistro,
  });

  // Convert JSON to Profesional
  factory Profesional.fromJson(Map<String, dynamic> json) {
    return Profesional(
      id: json['id'] as int?,
      nombre: json['nombre'] as String? ?? '',
      apellido: json['apellido'] as String? ?? '',
      email: (json['email'] ?? json['correo']) as String? ?? '',
      telefono: json['telefono'] as String? ?? '',
      especialidad: json['especialidad'] as String? ?? '',
      estado: json['estado'] as String? ?? 'pendiente',
      fechaRegistro: json['fechaRegistro'] != null
          ? DateTime.parse(json['fechaRegistro'])
          : null,
      codigoRegistro: json['codigo_registro'] as String? ?? json['codigoRegistro'] as String?,
      // IGNORADOS: fotoPerfil, documentoAcademico, universidad
    );
  }

  // Convert Profesional to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'especialidad': especialidad,
      'contrasena': contrasena,
      'estado': estado,
      'fechaRegistro': fechaRegistro?.toIso8601String(),
      'codigo_registro': codigoRegistro,
      // ELIMINADOS: fotoPerfil, documentoAcademico, universidad
    };
  }

  // CopyWith method
  Profesional copyWith({
    int? id,
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    String? especialidad,
    String? contrasena,
    String? estado,
    DateTime? fechaRegistro,
    String? codigoRegistro,
  }) {
    return Profesional(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      apellido: apellido ?? this.apellido,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      especialidad: especialidad ?? this.especialidad,
      contrasena: contrasena ?? this.contrasena,
      estado: estado ?? this.estado,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      codigoRegistro: codigoRegistro ?? this.codigoRegistro,
    );
  }

  @override
  String toString() =>
      'Profesional(id: $id, nombre: $nombre, apellido: $apellido, estado: $estado)';
}
