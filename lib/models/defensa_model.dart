class Defensa {
  final int? id;
  final String nombreEstudiante;
  final String estudiante;
  final String tipoDocumento;
  final DateTime fecha;
  final String hora;
  final String lugar;
  final String universidad;
  final String universidadNombre;
  final String estado;
  final double? monto;
  final DateTime? fechaCreacion;
  final DateTime? fechaFinalizacion;
  final int? maxProfesionales;
  final String? documentoAcademico; // NUEVO

  Defensa({
    this.id,
    required this.nombreEstudiante,
    String? estudiante,
    required this.tipoDocumento,
    required this.fecha,
    required this.hora,
    required this.lugar,
    required this.universidad,
    String? universidadNombre,
    this.estado = 'abierta',
    this.monto,
    this.fechaCreacion,
    this.fechaFinalizacion,
    this.maxProfesionales = 3,
    this.documentoAcademico, // NUEVO
  })  : estudiante = estudiante ?? nombreEstudiante,
        universidadNombre = universidadNombre ?? universidad;

  factory Defensa.fromJson(Map<String, dynamic> json) {
    // El backend envía estudiante, nosotros también lo usamos como nombreEstudiante
    final nombreEst = json['nombreEstudiante'] as String? ?? 
                      json['estudiante'] as String? ?? '';
    
    // Parsear monto - puede venir como string o number desde el backend
    double? parsedMonto;
    final montoValue = json['monto'] ?? json['monto_interno'];
    if (montoValue != null) {
      try {
        if (montoValue is num) {
          parsedMonto = montoValue.toDouble();
        } else if (montoValue is String) {
          parsedMonto = double.parse(montoValue);
        } else {
          parsedMonto = 0.0;
        }
      } catch (e) {
        print('[v0] Error parsing monto "$montoValue": $e');
        parsedMonto = 0.0;
      }
    } else {
      parsedMonto = 0.0;
    }
    
    // Parsear fecha
    DateTime parsedFecha;
    try {
      if (json['fecha'] != null) {
        parsedFecha = DateTime.parse(json['fecha'].toString());
      } else {
        parsedFecha = DateTime.now();
      }
    } catch (e) {
      print('[v0] Error parsing fecha: $e');
      parsedFecha = DateTime.now();
    }
    
    return Defensa(
      id: json['id'] as int?,
      nombreEstudiante: nombreEst,
      estudiante: json['estudiante'] as String?,
      tipoDocumento: json['tipoDocumento'] as String? ?? json['tipo_documento'] as String? ?? '',
      fecha: parsedFecha,
      hora: (json['hora'] as String? ?? json['hora'] as String? ?? '').trim(),
      lugar: (json['lugar'] as String? ?? '').trim(),
      universidad: (json['universidad'] as String? ?? '').trim(),
      universidadNombre: json['universidadNombre'] as String? ?? json['universidad_nombre'] as String?,
      estado: json['estado'] as String? ?? 'pendiente',
      monto: parsedMonto,
      fechaCreacion: json['fechaCreacion'] != null
          ? DateTime.parse(json['fechaCreacion'].toString())
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'].toString())
              : null,
      fechaFinalizacion: json['fechaFinalizacion'] != null
          ? DateTime.parse(json['fechaFinalizacion'].toString())
          : json['fecha_finalizacion'] != null
              ? DateTime.parse(json['fecha_finalizacion'].toString())
              : null,
      maxProfesionales: int.tryParse((json['maxProfesionales'] ?? json['max_profesionales'] ?? '3').toString()) ?? 3,
      documentoAcademico: json['documentoAcademico'] as String? ?? json['documento_academico'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'estudiante': nombreEstudiante,
      'tipo_documento': tipoDocumento,
      'fecha': fecha.toIso8601String().split('T')[0],
      'hora': hora,
      'lugar': lugar,
      'universidad': universidad,
      'universidad_nombre': universidadNombre,
      'estado': estado,
      'monto_interno': monto ?? 0,
      'max_profesionales': maxProfesionales ?? 3,
      'documento_academico': documentoAcademico, // NUEVO
      'fecha_finalizacion': fechaFinalizacion?.toIso8601String(),
    };
  }

  Defensa copyWith({
    int? id,
    String? nombreEstudiante,
    String? estudiante,
    String? tipoDocumento,
    DateTime? fecha,
    String? hora,
    String? lugar,
    String? universidad,
    String? universidadNombre,
    String? estado,
    double? monto,
    DateTime? fechaCreacion,
    DateTime? fechaFinalizacion,
    int? maxProfesionales,
    String? documentoAcademico, // NUEVO
  }) {
    return Defensa(
      id: id ?? this.id,
      nombreEstudiante: nombreEstudiante ?? this.nombreEstudiante,
      estudiante: estudiante ?? this.estudiante,
      tipoDocumento: tipoDocumento ?? this.tipoDocumento,
      fecha: fecha ?? this.fecha,
      hora: hora ?? this.hora,
      lugar: lugar ?? this.lugar,
      universidad: universidad ?? this.universidad,
      universidadNombre: universidadNombre ?? this.universidadNombre,
      estado: estado ?? this.estado,
      monto: monto ?? this.monto,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaFinalizacion: fechaFinalizacion ?? this.fechaFinalizacion,
      maxProfesionales: maxProfesionales ?? this.maxProfesionales,
      documentoAcademico: documentoAcademico ?? this.documentoAcademico, // NUEVO
    );
  }

  @override
  String toString() =>
      'Defensa(id: $id, estudiante: $nombreEstudiante, estado: $estado)';
}
