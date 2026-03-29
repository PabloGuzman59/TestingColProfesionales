import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../models/profesional_model.dart';
import 'perfil_profesional.dart';

class AdminProfesionalDetalleScreen extends StatefulWidget {
  final Profesional profesional;

  const AdminProfesionalDetalleScreen({
    super.key,
    required this.profesional,
  });

  @override
  State<AdminProfesionalDetalleScreen> createState() =>
      _AdminProfesionalDetalleScreenState();
}

class _AdminProfesionalDetalleScreenState
    extends State<AdminProfesionalDetalleScreen> {
  late TextEditingController nombreController;
  late TextEditingController apellidoController;
  late TextEditingController emailController;
  late TextEditingController telefonoController;
  late TextEditingController especialidadController;
  late TextEditingController universidadController;

  bool isEditing = false;
  bool isLoading = false;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    nombreController =
        TextEditingController(text: widget.profesional.nombre);
    apellidoController =
        TextEditingController(text: widget.profesional.apellido);
    emailController = TextEditingController(text: widget.profesional.email);
    telefonoController =
        TextEditingController(text: widget.profesional.telefono);
    especialidadController =
        TextEditingController(text: widget.profesional.especialidad);
   
  }

  @override
  void dispose() {
    nombreController.dispose();
    apellidoController.dispose();
    emailController.dispose();
    telefonoController.dispose();
    especialidadController.dispose();
    universidadController.dispose();
    super.dispose();
  }

  Future<void> _updateProfesional() async {
    setState(() {
      isLoading = true;
    });

    try {
      final updatedProfesional = widget.profesional.copyWith(
        nombre: nombreController.text,
        apellido: apellidoController.text,
        email: emailController.text,
        telefono: telefonoController.text,
        especialidad: especialidadController.text,
      );

      final response = await ApiService.updateProfesional(
          widget.profesional.id ?? 0, updatedProfesional);

      if (!mounted) return;

      setState(() {
        isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profesional actualizado exitosamente')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Color _getStatusColor(String estado) {
    switch (estado.toLowerCase()) {
      case 'aprobado':
        return Color(0xFF2FC66F);
      case 'rechazado':
        return Color(0xFFE74C3C);
      default:
        return Color(0xFFF5A623);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Perfil Profesional',
          style: TextStyle(color: Color(0xFF2C3E50), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, true),
        ),
        actions: [
          if (!isEditing)
            IconButton(
              icon: Icon(Icons.person),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PerfilProfesional(
                      profesionalId: widget.profesional.id ?? 0,
                    ),
                  ),
                );
              },
              tooltip: 'Ver Perfil',
            ),
          if (!isEditing)
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  isEditing = true;
                });
              },
            ),
        ],
      ),
      backgroundColor: Color(0xFFF5F6FA),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(0),
        child: Column(
          children: [
            // Profile Header Card
            Container(
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Avatar with initials
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Color(0xFF4A90E2),
                      child: Text(
                        '${widget.profesional.nombre[0]}${widget.profesional.apellido[0]}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 16),
                    // Name and specialty
                    Text(
                      '${widget.profesional.nombre} ${widget.profesional.apellido}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 4),
                    Text(
                      widget.profesional.especialidad,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF7F8C8D),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 12),
                    // Status Badge
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(widget.profesional.estado)
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        widget.profesional.estado[0].toUpperCase() +
                            widget.profesional.estado.substring(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(widget.profesional.estado),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Contact Info
            Padding(
              padding: EdgeInsets.all(16),
              child: Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(Icons.email_outlined, 'Email',
                          widget.profesional.email),
                      SizedBox(height: 12),
                      _buildInfoRow(Icons.phone_outlined, 'Teléfono',
                          widget.profesional.telefono),
                      SizedBox(height: 12),
                      _buildInfoRow(Icons.badge_outlined, 'Código Registro',
                          widget.profesional.codigoRegistro ?? 'No asignado'),
                    ],
                  ),
                ),
              ),
            ),

            // Assign Button - Only show if pending
            if (widget.profesional.estado.toLowerCase() == 'pendiente')
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Aceptar Profesional'),
                            content: Text('¿Deseas aceptar a ${widget.profesional.nombre} ${widget.profesional.apellido}?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text('Cancelar'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Profesional aceptado')),
                                  );
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF4A90E2)),
                                child: Text('Aceptar', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outlined),
                        SizedBox(width: 8),
                        Text(
                          'Aceptar Profesional',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            SizedBox(height: 20),

            // Earnings Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: FutureBuilder<Map<String, dynamic>>(
                future: ApiService.getProfesionalMontos(widget.profesional.id ?? 0),
                builder: (context, snapshot) {
                  double totalGanado = 0;
                  double totalPendiente = 0;

                  if (snapshot.hasData && snapshot.data!['success']) {
                    var ganado = snapshot.data!['totalGanado'] ?? 0;
                    var pendiente = snapshot.data!['totalPendiente'] ?? 0;
                    
                    if (ganado is String) {
                      totalGanado = double.tryParse(ganado) ?? 0.0;
                    } else {
                      totalGanado = (ganado as num).toDouble();
                    }
                    
                    if (pendiente is String) {
                      totalPendiente = double.tryParse(pendiente) ?? 0.0;
                    } else {
                      totalPendiente = (pendiente as num).toDouble();
                    }
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 0,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF2FC66F)                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.attach_money,
                                    color: Color(0xFF2FC66F),
                                    size: 28,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Total Ganado',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7F8C8D),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Bs. ${totalGanado.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          elevation: 0,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFF5A623)                            .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.pending_actions,
                                    color: Color(0xFFF5A623),
                                    size: 28,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'Pendiente',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF7F8C8D),
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Bs. ${totalPendiente.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            SizedBox(height: 20),

            // Available Hours Section
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Horarios Disponibles',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: 12),
                  FutureBuilder<Map<String, dynamic>>(
                    future: ApiService.getProfesionalHorarios(widget.profesional.id ?? 0),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Card(
                          elevation: 0,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        );
                      }

                      List<dynamic> horarios = [];
                      if (snapshot.hasData && snapshot.data!['horarios'] != null) {
                        horarios = snapshot.data!['horarios'] as List<dynamic>;
                      }

                      if (horarios.isEmpty) {
                        return Card(
                          elevation: 0,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('Sin horarios configurados', style: TextStyle(color: Color(0xFF999999))),
                          ),
                        );
                      }

                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Column(
                            children: horarios.map<Widget>((h) {
                              final dia = h['dia'] ?? 'N/A';
                              final horaInicio = h['hora_inicio'] ?? 'N/A';
                              final horaFin = h['hora_fin'] ?? 'N/A';
                              return _buildScheduleRow(dia, '$horaInicio - $horaFin');
                            }).toList(),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Color(0xFF7F8C8D),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF7F8C8D),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF2C3E50),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleRow(String day, String time) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            day,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF2C3E50),
              fontWeight: FontWeight.w500,
            ),
          ),
          Spacer(),
          Text(
            time,
            style: TextStyle(
              fontSize: 13,
              color: Color(0xFF4A90E2),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
