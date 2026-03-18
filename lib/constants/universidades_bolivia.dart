/// Lista completa de universidades de Bolivia
class UniversidadesBolivia {
  static const List<String> todas = [
    'Universidad Autónoma de Bolivia',
    'Universidad Mayor de San Andrés (UMSA)',
    'Universidad Católica Boliviana San Pablo',
    'Universidad Privada Boliviana',
    'Universidad del Valle',
    'Universidad Autónoma Tomás Frías',
    'Universidad Técnica de Oruro',
    'Universidad Autónoma Juan Misael Saracho',
    'Universidad Autónoma Gabriel René Moreno',
    'Universidad de Aquino Bolivia',
    'Universidad Franz Tamayo',
    'Universidad Andina Simón Bolívar',
    'Universidad Metropolitana de Bolivia',
    'Universidad para la Especialización en Salud',
    'Universidad del Fútbol',
    'Universidad Evangélica Boliviana',
    'Universidad Nuestra Señora de La Paz',
    'Universidad Salesiana de Bolivia',
    'Universidad Loyola de Bolivia',
    'Universidad Amazónica de Pando',
    'Universidad Otra'
  ];

  static const List<String> tiposDocumento = [
    'Tesis',
    'Proyecto de Grado',
    'Trabajo Final',
    'Monografía',
    'Otro'
  ];

  // Método para obtener lista con opción de otra universidad
  static List<String> obtenerUniversidades() {
    return [...todas];
  }

  // Método para validar si es una universidad conocida
  static bool esUniversidadConocida(String universidad) {
    return todas.contains(universidad);
  }
}
