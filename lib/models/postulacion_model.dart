// Importar Defensa para referencia circular
import 'defensa_model.dart';

class Postulacion {
  final int? id;
  final int defensaId;
  final int profesionalId;
  final String nombreProfesional;
  final String especialidadProfesional;
  final String estado;
  final DateTime? fechaPostulacion;
  final Defensa? defensa;
  final String? motivoRechazo; // Nuevo campo para motivo de rechazo
  final String? constanciaAsistencia; // Nuevo campo para foto de asistencia

  Postulacion({
    this.id,
    required this.defensaId,
    required this.profesionalId,
    required this.nombreProfesional,
    required this.especialidadProfesional,
    this.estado = 'pendiente',
    this.fechaPostulacion,
    this.defensa,
    this.motivoRechazo,
    this.constanciaAsistencia,
  });

  factory Postulacion.fromJson(Map<String, dynamic> json) {
    try {
      // Construir nombre completo si viene en campos separados
      String nombre = '';
      if (json['nombre'] != null && json['nombre'].toString().isNotEmpty) {
        nombre = json['nombre'].toString();
        if (json['apellido'] != null && json['apellido'].toString().isNotEmpty) {
          nombre = '$nombre ${json['apellido']}';
        }
      }
      // Usar nombreProfesional si existe, sino construir del nombre completo
      final nombreFinal = json['nombreProfesional'] as String? ?? 
          json['nombre_profesional'] as String? ?? 
          (nombre.isNotEmpty ? nombre : 'Profesional Sin Nombre');
      
      // Parsear defensa con mejor manejo de errores
      Defensa? defensaParsed;
      try {
        if (json['defensa'] != null && json['defensa'] is Map<String, dynamic>) {
          defensaParsed = Defensa.fromJson(json['defensa'] as Map<String, dynamic>);
        }
      } catch (e) {
        print('[v0] Error parsing defensa in postulacion: $e');
        defensaParsed = null;
      }
      
      return Postulacion(
        id: json['id'] as int?,
        defensaId: json['defensaId'] as int? ?? json['defensa_id'] as int? ?? 0,
        profesionalId: json['profesionalId'] as int? ?? json['profesional_id'] as int? ?? 0,
        nombreProfesional: nombreFinal,
        especialidadProfesional: json['especialidadProfesional'] as String? ?? json['especialidad_profesional'] as String? ?? json['especialidad'] as String? ?? '',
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
      );
    } catch (e) {
      print('[v0] Critical error parsing postulacion: $e');
      print('[v0] Problematic json: $json');
      // Return minimal valid postulacion
      return Postulacion(
        id: json['id'] as int?,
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
    );
  }

  @override
  String toString() => 'Postulacion(id: $id, defensaId: $defensaId, profesional: $nombreProfesional, estado: $estado)';
}
