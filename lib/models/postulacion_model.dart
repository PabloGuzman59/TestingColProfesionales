// Importar Defensa para referencia circular
import 'defensa_model.dart';

class Postulacion {
  final int id;
  final int defensaId;
  final int profesionalId;
  final String nombreProfesional;
  final String especialidadProfesional;
  final String estado;
  final DateTime? fechaPostulacion;
  final Defensa? defensa;
  final String? motivoRechazo;
  final String? constanciaAsistencia;
  final String? comprobantePago;
  final double? montoPago;
  final String? estadoPago;

  Postulacion({
    required this.id,
    required this.defensaId,
    required this.profesionalId,
    required this.nombreProfesional,
    required this.especialidadProfesional,
    this.estado = 'pendiente',
    this.fechaPostulacion,
    this.defensa,
    this.motivoRechazo,
    this.constanciaAsistencia,
    this.comprobantePago,
    this.montoPago,
    this.estadoPago,
  });

  factory Postulacion.fromJson(Map<String, dynamic> json) {
    try {
      // Función auxiliar para convertir a double de forma segura
      double? _parseDouble(dynamic value) {
        if (value == null) return null;
        if (value is double) return value;
        if (value is int) return value.toDouble();
        if (value is String) return double.tryParse(value);
        return null;
      }

      // Construir nombre completo si viene en campos separados
      String nombre = '';
      if (json['nombre'] != null && json['nombre'].toString().isNotEmpty) {
        nombre = json['nombre'].toString();
        if (json['apellido'] != null && json['apellido'].toString().isNotEmpty) {
          nombre = '$nombre ${json['apellido']}';
        }
      }

      final nombreFinal = json['nombreProfesional'] as String? ??
          json['nombre_profesional'] as String? ??
          (nombre.isNotEmpty ? nombre : 'Profesional Sin Nombre');

      // Parsear defensa con manejo de errores
      Defensa? defensaParsed;
      try {
        if (json['defensa'] != null && json['defensa'] is Map<String, dynamic>) {
          defensaParsed = Defensa.fromJson(json['defensa'] as Map<String, dynamic>);
        }
      } catch (e) {
        print('[v0] Error parsing defensa in postulacion: $e');
      }

      return Postulacion(
        id: json['id'] as int,
        defensaId: json['defensaId'] as int? ?? json['defensa_id'] as int? ?? 0,
        profesionalId: json['profesionalId'] as int? ?? json['profesional_id'] as int? ?? 0,
        nombreProfesional: nombreFinal,
        especialidadProfesional: json['especialidadProfesional'] as String? ??
            json['especialidad_profesional'] as String? ??
            json['especialidad'] as String? ??
            '',
        estado: json['estado'] as String? ?? 'pendiente',
        fechaPostulacion: json['fechaPostulacion'] != null
            ? DateTime.parse(json['fechaPostulacion'].toString())
            : json['fecha_postulacion'] != null
                ? DateTime.parse(json['fecha_postulacion'].toString())
                : json['created_at'] != null
                    ? DateTime.parse(json['created_at'].toString())
                    : null,
        defensa: defensaParsed,
        motivoRechazo: json['motivoRechazo'] as String? ?? json['motivo_rechazo'] as String?,
        constanciaAsistencia: json['constanciaAsistencia'] as String? ?? json['constancia_asistencia'] as String?,
        comprobantePago: json['comprobantePago'] as String? ?? 
                        json['comprobante_pago'] as String? ?? 
                        json['comprobante'] as String?,  // Also check for 'comprobante' field
        montoPago: _parseDouble(json['montoPago']) ?? _parseDouble(json['monto_pago']) ?? _parseDouble(json['monto_pagado']),
        estadoPago: json['estadoPago'] as String? ?? json['estado_pago'] as String? ?? json['pago_estado'] as String?,
      );
    } catch (e) {
      print('[v0] Critical error parsing postulacion: $e');
      print('[v0] Problematic json: $json');
      // Retornar postulación mínima válida
      return Postulacion(
        id: json['id'] as int,
        defensaId: json['defensaId'] as int? ?? json['defensa_id'] as int? ?? 0,
        profesionalId: json['profesionalId'] as int? ?? json['profesional_id'] as int? ?? 0,
        nombreProfesional: 'Error Parsing',
        especialidadProfesional: '',
        estado: 'pendiente',
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'defensaId': defensaId,
      'profesionalId': profesionalId,
      'nombreProfesional': nombreProfesional,
      'especialidadProfesional': especialidadProfesional,
      'estado': estado,
      'fechaPostulacion': fechaPostulacion?.toIso8601String(),
      'motivoRechazo': motivoRechazo,
      'constanciaAsistencia': constanciaAsistencia,
      'comprobantePago': comprobantePago,
      'montoPago': montoPago,
      'estadoPago': estadoPago,
    };
  }

  Postulacion copyWith({
    int? id,
    int? defensaId,
    int? profesionalId,
    String? nombreProfesional,
    String? especialidadProfesional,
    String? estado,
    DateTime? fechaPostulacion,
    Defensa? defensa,
    String? motivoRechazo,
    String? constanciaAsistencia,
    String? comprobantePago,
    double? montoPago,
    String? estadoPago,
  }) {
    return Postulacion(
      id: id ?? this.id,
      defensaId: defensaId ?? this.defensaId,
      profesionalId: profesionalId ?? this.profesionalId,
      nombreProfesional: nombreProfesional ?? this.nombreProfesional,
      especialidadProfesional: especialidadProfesional ?? this.especialidadProfesional,
      estado: estado ?? this.estado,
      fechaPostulacion: fechaPostulacion ?? this.fechaPostulacion,
      defensa: defensa ?? this.defensa,
      motivoRechazo: motivoRechazo ?? this.motivoRechazo,
      constanciaAsistencia: constanciaAsistencia ?? this.constanciaAsistencia,
      comprobantePago: comprobantePago ?? this.comprobantePago,
      montoPago: montoPago ?? this.montoPago,
      estadoPago: estadoPago ?? this.estadoPago,
    );
  }

  @override
  String toString() => 'Postulacion(id: $id, defensaId: $defensaId, profesional: $nombreProfesional, estado: $estado)';
}
