class Horario {
  final int? id;
  final int usuarioId;
  final String dia; // Lunes, Martes, etc.
  final String horaInicio; // HH:MM
  final String horaFin; // HH:MM
  final DateTime? createdAt;

  Horario({
    this.id,
    required this.usuarioId,
    required this.dia,
    required this.horaInicio,
    required this.horaFin,
    this.createdAt,
  });

  factory Horario.fromJson(Map<String, dynamic> json) {
    return Horario(
      id: json['id'] as int?,
      usuarioId: json['usuario_id'] as int? ?? 0,
      dia: json['dia'] as String? ?? '',
      horaInicio: json['hora_inicio'] as String? ?? '',
      horaFin: json['hora_fin'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'dia': dia,
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  @override
  String toString() => 'Horario(id: $id, dia: $dia, $horaInicio-$horaFin)';
}
