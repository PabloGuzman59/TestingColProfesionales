import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/profesional_model.dart';
import '../../../models/horario_model.dart';

class PerfilProfesional extends StatefulWidget {
  final int profesionalId;

  const PerfilProfesional({
    required this.profesionalId,
  });

  @override
  _PerfilProfesionalState createState() => _PerfilProfesionalState();
}

class _PerfilProfesionalState extends State<PerfilProfesional> {
  late Future<Map<String, dynamic>> _profesionalData;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadProfesionalData();
  }

  void _loadProfesionalData() {
    setState(() {
      _profesionalData = _fetchProfesionalData();
    });
  }

  Future<Map<String, dynamic>> _fetchProfesionalData() async {
    try {
      // Get profesional details
      final profesionalResult = await apiService.getProfesional(widget.profesionalId);
      print('[v0] Profesional data: $profesionalResult');
      
      // Get profesional horarios (using static method)
      final horariosResult = await ApiService.getHorarios(widget.profesionalId);
      print('[v0] Horarios result: $horariosResult');
      
      return {
        'profesional': profesionalResult,
        'horarios': horariosResult['horarios'] ?? [],
      };
    } catch (e) {
      print('[v0] Error in _fetchProfesionalData: $e');
      throw Exception('Error loading profesional data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Perfil Profesional"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _profesionalData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return Center(child: Text('No data found'));
          }

          final data = snapshot.data!;
          final profesional = data['profesional'] as Map<String, dynamic>;
          final horarios = data['horarios'] as List<dynamic>;

          final nombre = profesional['nombre'] ?? 'N/A';
          final apellido = profesional['apellido'] ?? '';
          final especialidad = profesional['especialidad'] ?? 'N/A';
          final email = profesional['correo'] ?? 'N/A';
          final telefono = profesional['telefono'] ?? 'N/A';

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFF4A90E2),
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "$nombre $apellido",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    especialidad,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF666666),
                    ),
                  ),
                  SizedBox(height: 24),
                  
                  // Contact Info Card
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Información de Contacto',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          _contactInfoRow('Email:', email),
                          SizedBox(height: 8),
                          _contactInfoRow('Teléfono:', telefono),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // Horarios Disponibles
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Horarios Disponibles',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          if (horarios.isEmpty)
                            Text(
                              'Sin horarios configurados',
                              style: TextStyle(
                                color: Color(0xFF999999),
                              ),
                            )
                          else
              Column(
                children: horarios.map<Widget>((h) {
                  final dia = h['dia'] ?? 'N/A';
                  final horaInicio = h['hora_inicio'] ?? 'N/A';
                  final horaFin = h['hora_fin'] ?? 'N/A';
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.access_time, size: 20, color: Color(0xFF4A90E2)),
                        SizedBox(width: 12),
                        Text(
                          '$dia - $horaInicio a $horaFin',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _contactInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF666666),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: Color(0xFF2C3E50),
            ),
          ),
        ),
      ],
    );
  }
}
