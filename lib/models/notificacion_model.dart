class Notificacion {
  final int id;
  final int usuarioId;
  final String tipo;
  final int? defensaId;
  final int? profesionalId;
  final String? motivo;
  final String titulo;
  final String mensaje;
  final bool leida;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Datos adicionales para mostrar
  final String? estudianteName;
  final String? defensaFecha;
  final String? defensaHora;
  final String? profesionalNombre;
  final String? profesionalApellido;

  Notificacion({
    required this.id,
    required this.usuarioId,
    required this.tipo,
    this.defensaId,
    this.profesionalId,
    this.motivo,
    required this.titulo,
    required this.mensaje,
    required this.leida,
    required this.createdAt,
    required this.updatedAt,
    this.estudianteName,
    this.defensaFecha,
    this.defensaHora,
    this.profesionalNombre,
    this.profesionalApellido,
  });

  factory Notificacion.fromJson(Map<String, dynamic> json) {
    return Notificacion(
      id: json['id'] ?? 0,
      usuarioId: json['usuario_id'] ?? 0,
      tipo: json['tipo'] ?? '',
      defensaId: json['defensa_id'],
      profesionalId: json['profesional_id'],
      motivo: json['motivo'],
      titulo: json['titulo'] ?? '',
      mensaje: json['mensaje'] ?? '',
      leida: json['leida'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      estudianteName: json['estudiante'],
      defensaFecha: json['fecha'],
      defensaHora: json['hora'],
      profesionalNombre: json['profesional_nombre'],
      profesionalApellido: json['profesional_apellido'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'tipo': tipo,
      'defensa_id': defensaId,
      'profesional_id': profesionalId,
      'motivo': motivo,
      'titulo': titulo,
      'mensaje': mensaje,
      'leida': leida,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'estudiante': estudianteName,
      'fecha': defensaFecha,
      'hora': defensaHora,
      'profesional_nombre': profesionalNombre,
      'profesional_apellido': profesionalApellido,
    };
  }

  String getTipoLabel() {
    switch (tipo) {
      case 'defensa_creada':
        return 'Nueva Defensa Disponible';
      case 'postulacion_aceptada':
        return 'Postulación Aceptada';
      case 'postulacion_rechazada':
        return 'Postulación Rechazada';
      case 'admin_postulacion':
        return 'Postulación del Admin';
      case 'pago_realizado':
        return 'Pago Realizado';
      case 'nueva_postulacion':
        return 'Nueva Postulación';
      case 'constancia_subida':
        return 'Constancia Subida';
      default:
        return tipo;
    }
  }

  String getTipoIcon() {
    switch (tipo) {
      case 'defensa_creada':
        return '📋';
      case 'postulacion_aceptada':
        return '✅';
      case 'postulacion_rechazada':
        return '❌';
      case 'admin_postulacion':
        return '👨‍💼';
      case 'pago_realizado':
        return '💰';
      case 'nueva_postulacion':
        return '📝';
      case 'constancia_subida':
        return '📄';
      default:
        return '🔔';
    }
  }

  bool get isUnread => !leida;

  String getTimeAgo() {
    final now = DateTime.now();
    final diff = now.difference(createdAt);

    if (diff.inMinutes < 1) {
      return 'Hace un momento';
    } else if (diff.inMinutes < 60) {
      return 'Hace ${diff.inMinutes} minutos';
    } else if (diff.inHours < 24) {
      return 'Hace ${diff.inHours} horas';
    } else if (diff.inDays < 7) {
      return 'Hace ${diff.inDays} días';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }
}
