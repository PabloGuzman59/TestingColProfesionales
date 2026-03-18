class Pago {
  final int? id;
  final int profesionalId;
  final int defensaId;
  final String nombreProfesional;
  final String proyectoGrado;
  final double monto;
  final double montoPagado;
  final String estado; // pendiente, comprobante_subido, aprobado, rechazado
  final String? comprobante;
  final String? comprobantePath;
  final DateTime fechaPago;
  final DateTime? fechaAprobacion;
  final String? observaciones;

  Pago({
    this.id,
    required this.profesionalId,
    this.defensaId = 0,
    required this.nombreProfesional,
    required this.proyectoGrado,
    required this.monto,
    this.montoPagado = 0.0,
    this.estado = 'pendiente',
    this.comprobante,
    this.comprobantePath,
    required this.fechaPago,
    this.fechaAprobacion,
    this.observaciones,
  });

  factory Pago.fromJson(Map<String, dynamic> json) {
    // Función auxiliar para convertir valor a double de forma segura
    double _toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        try {
          return double.parse(value);
        } catch (e) {
          return 0.0;
        }
      }
      return 0.0;
    }

    return Pago(
      id: json['id'] as int?,
      profesionalId: (json['profesionalId'] as int?) ?? (json['profesional_id'] as int?) ?? 0,
      defensaId: (json['defensaId'] as int?) ?? (json['defensa_id'] as int?) ?? 0,
      nombreProfesional: (json['nombreProfesional'] as String?) ?? (json['nombre'] as String?) ?? '',
      proyectoGrado: (json['proyectoGrado'] as String?) ?? (json['estudiante'] as String?) ?? '',
      monto: _toDouble(json['monto'] ?? json['monto_interno']),
      montoPagado: _toDouble(json['montoPagado'] ?? json['monto_pagado']),
      estado: json['estado'] as String? ?? 'pendiente',
      comprobante: json['comprobante'] as String?,
      comprobantePath: json['comprobantePath'] as String?,
      fechaPago: json['fechaPago'] != null
          ? DateTime.parse(json['fechaPago'] as String)
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now(),
      fechaAprobacion: json['fechaAprobacion'] != null
          ? DateTime.parse(json['fechaAprobacion'] as String)
          : json['fecha_pago'] != null
              ? DateTime.parse(json['fecha_pago'] as String)
              : null,
      observaciones: json['observaciones'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profesionalId': profesionalId,
      'defensaId': defensaId,
      'nombreProfesional': nombreProfesional,
      'proyectoGrado': proyectoGrado,
      'monto': monto,
      'montoPagado': montoPagado,
      'estado': estado,
      'comprobante': comprobante,
      'comprobantePath': comprobantePath,
      'fechaPago': fechaPago.toIso8601String(),
      'fechaAprobacion': fechaAprobacion?.toIso8601String(),
      'observaciones': observaciones,
    };
  }

  Pago copyWith({
    int? id,
    int? profesionalId,
    int? defensaId,
    String? nombreProfesional,
    String? proyectoGrado,
    double? monto,
    double? montoPagado,
    String? estado,
    String? comprobante,
    String? comprobantePath,
    DateTime? fechaPago,
    DateTime? fechaAprobacion,
    String? observaciones,
  }) {
    return Pago(
      id: id ?? this.id,
      profesionalId: profesionalId ?? this.profesionalId,
      defensaId: defensaId ?? this.defensaId,
      nombreProfesional: nombreProfesional ?? this.nombreProfesional,
      proyectoGrado: proyectoGrado ?? this.proyectoGrado,
      monto: monto ?? this.monto,
      montoPagado: montoPagado ?? this.montoPagado,
      estado: estado ?? this.estado,
      comprobante: comprobante ?? this.comprobante,
      comprobantePath: comprobantePath ?? this.comprobantePath,
      fechaPago: fechaPago ?? this.fechaPago,
      fechaAprobacion: fechaAprobacion ?? this.fechaAprobacion,
      observaciones: observaciones ?? this.observaciones,
    );
  }
}
